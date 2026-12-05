#include "developer_studio_debug_symbols.h"

#include "test_check.h"
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <vector>

using namespace guidexos::developer_studio;

struct Memory {
    uint64_t base;
    uint8_t bytes[0x30000];
};

static bool readMemory(void* userData, uint64_t sessionGeneration, uint64_t processId,
                       uint64_t runtimeId, uint64_t threadId, uint64_t stopGeneration,
                       uint64_t address, uint8_t* bytes, uint32_t requested, uint32_t* returned) {
    Memory* memory = static_cast<Memory*>(userData);
    if (returned) *returned = 0;
    if (!memory || sessionGeneration != 9 || processId != 42 || runtimeId != 77 || threadId != 11 ||
        stopGeneration != 5 || !bytes || requested == 0 || address < memory->base ||
        requested > sizeof(memory->bytes) || address - memory->base > sizeof(memory->bytes) - requested) return false;
    for (uint32_t i = 0; i < requested; ++i) bytes[i] = memory->bytes[address - memory->base + i];
    if (returned) *returned = requested;
    return true;
}

static std::vector<unsigned char> readFile(const char* path, const char* fallback) {
    std::ifstream input(path, std::ios::binary);
    if (!input.good()) { input.clear(); input.open(fallback, std::ios::binary); }
    TEST_CHECK(input.good());
    input.seekg(0, std::ios::end);
    const std::streamsize size = input.tellg();
    input.seekg(0, std::ios::beg);
    std::vector<unsigned char> bytes(static_cast<size_t>(size));
    input.read(reinterpret_cast<char*>(bytes.data()), size);
    TEST_CHECK(input.good() || input.eof());
    return bytes;
}

static void put32(Memory* memory, uint64_t address, uint32_t value) {
    TEST_CHECK(memory && address >= memory->base && address - memory->base + 4 <= sizeof(memory->bytes));
    for (uint32_t i = 0; i < 4; ++i) memory->bytes[address - memory->base + i] = static_cast<uint8_t>(value >> (i * 8));
}

static void put64(Memory* memory, uint64_t address, uint64_t value) {
    TEST_CHECK(memory && address >= memory->base && address - memory->base + 8 <= sizeof(memory->bytes));
    for (uint32_t i = 0; i < 8; ++i) memory->bytes[address - memory->base + i] = static_cast<uint8_t>(value >> (i * 8));
}

static const DebugDwarfVariable* findVariable(const DebugDwarfMapper& mapper,
                                              const DebugDwarfVariableView& view, const char* name) {
    for (uint32_t i = 0; i < view.variableCount; ++i)
        if (std::strcmp(view.variables[i].name, name) == 0) return &view.variables[i];
    (void)mapper;
    return 0;
}

static DebugDwarfValueNode* childByName(DebugDwarfVariableView* view, uint64_t parentId, const char* name) {
    TEST_CHECK(view && parentId > 0 && parentId <= view->nodeCount);
    DebugDwarfValueNode& parent = view->nodes[parentId - 1];
    for (uint32_t i = 0; i < parent.childCount; ++i) {
        const uint64_t childId = parent.childNodeIds[i];
        if (childId > 0 && childId <= view->nodeCount && std::strcmp(view->nodes[childId - 1].name, name) == 0)
            return &view->nodes[childId - 1];
    }
    return 0;
}

static uint64_t findFunctionAddress(const DebugDwarfMapper& mapper, const char* name) {
    for (uint32_t i = 0; i < mapper.debugInfoFunctionCount; ++i)
        if (std::strcmp(mapper.debugFunctions[i].name, name) == 0) return mapper.debugFunctions[i].lowPc;
    return 0;
}

static uint64_t findTypeDie(const DebugDwarfMapper& mapper, const char* name) {
    for (uint32_t i = 0; i < mapper.debugInfoDieCount; ++i) {
        const DebugDwarfDieInfo& die = mapper.dies[i];
        if ((die.tag == 0x13 || die.tag == 0x02 || die.tag == 0x17) &&
            std::strcmp(die.name, name) == 0) return die.offset;
    }
    return 0;
}

static uint64_t frameLocation(const DebugDwarfMapper& mapper, const DebugDwarfVariable& variable,
                             uint64_t frameBase) {
    TEST_CHECK(variable.dieOffset != 0);
    int index = -1;
    for (uint32_t i = 0; i < mapper.debugInfoVariableCount; ++i)
        if (mapper.debugVariables[i].dieOffset == variable.dieOffset) { index = static_cast<int>(mapper.debugVariables[i].dieIndex); break; }
    TEST_CHECK(index >= 0);
    const DebugDwarfDieInfo& die = mapper.dies[index];
    TEST_CHECK(die.hasLocation && !die.locationIsList && die.locationLength >= 2 && die.location[0] == 0x91);
    int64_t value = 0;
    uint32_t shift = 0;
    uint8_t byte = 0;
    uint32_t cursor = 1;
    do {
        TEST_CHECK(cursor < die.locationLength);
        byte = die.location[cursor++];
        value |= static_cast<int64_t>(byte & 0x7f) << shift;
        shift += 7;
    } while ((byte & 0x80) != 0 && shift < 64);
    if (shift < 64 && (byte & 0x40) != 0) value |= static_cast<int64_t>(UINT64_MAX << shift);
    return value >= 0 ? frameBase + static_cast<uint64_t>(value) : frameBase - static_cast<uint64_t>(-(value + 1)) - 1u;
}

static DebugDwarfMemberInfo memberNamed(const DebugDwarfMapper& mapper, uint64_t typeOffset, const char* name) {
    for (uint32_t depth = 0; depth < kDebugDwarfMaxTypeDepth; ++depth) {
        const DebugDwarfDieInfo* die = 0;
        for (uint32_t i = 0; i < mapper.debugInfoDieCount; ++i)
            if (mapper.dies[i].offset == typeOffset) { die = &mapper.dies[i]; break; }
        TEST_CHECK(die);
        if (die->tag == 0x0f || die->tag == 0x16 || die->tag == 0x26 || die->tag == 0x35) {
            TEST_CHECK(die->hasType);
            typeOffset = die->typeReference;
        } else break;
    }
    DebugDwarfTypeInfo type = {};
    TEST_CHECK(DebugDwarfDescribeType(&mapper, typeOffset, &type));
    for (uint32_t i = 0; i < type.memberCount; ++i) {
        DebugDwarfMemberInfo member = {};
        TEST_CHECK(DebugDwarfDescribeMember(&mapper, typeOffset, i, &member));
        if (std::strcmp(member.name, name) == 0) return member;
    }
    TEST_CHECK(false);
    return DebugDwarfMemberInfo();
}

static uint64_t memberAddress(const DebugDwarfMapper& mapper, uint64_t base,
                              uint64_t typeOffset, const char* name) {
    const DebugDwarfMemberInfo member = memberNamed(mapper, typeOffset, name);
    TEST_CHECK(member.hasByteOffset && !member.byteOffsetIsExpression && member.byteOffset >= 0);
    return base + static_cast<uint64_t>(member.byteOffset);
}

int main() {
    const std::string phase10Root = std::filesystem::absolute("tests/fixtures/debugger-phase10").string();
    const std::vector<unsigned char> elf = readFile(
        "tests/fixtures/debugger-phase10/build/bin/amd64/debugger-phase10.elf",
        "../tests/fixtures/debugger-phase10/build/bin/amd64/debugger-phase10.elf");
    char sha[65] = {};
    TEST_CHECK(DebugDwarfComputeSha256(elf.data(), elf.size(), sha, sizeof(sha)));
    static DebugDwarfMapper mapper = {};
    DebugDwarfError error = DebugDwarfError::None;
    TEST_CHECK(DebugDwarfMapperLoad(&mapper, phase10Root.c_str(),
                                "phase10", "native", "amd64", "build/bin/amd64/debugger-phase10.elf",
                                elf.size(), sha, 9, elf.data(), elf.size(), 10, &error));
    TEST_CHECK(mapper.debugInfoReady && mapper.dwarfVersion == 5);
    const uint64_t incompleteTypeDie = findTypeDie(mapper, "gx_file_info");
    TEST_CHECK(incompleteTypeDie != 0);
    DebugDwarfTypeInfo incompleteType = {};
    TEST_CHECK(DebugDwarfDescribeType(&mapper, incompleteTypeDie, &incompleteType));
    TEST_CHECK(!incompleteType.complete && incompleteType.memberCount == 0);
    const uint64_t inspectAddress = findFunctionAddress(mapper, "inspect");
    TEST_CHECK(inspectAddress != 0);

    static Memory memory = {};
    memory.base = 0x700000;
    const uint64_t frameBase = 0x700100;
    const uint64_t configTarget = 0x710000;
    DebugDwarfFrameContext frame = {};
    frame.frameIndex = 0;
    frame.instructionAddress = inspectAddress;
    frame.processId = 42;
    frame.nativeRuntimeId = 77;
    frame.threadId = 11;
    frame.sessionGeneration = 9;
    frame.stopGeneration = 5;
    frame.frameBaseKnown = true;
    frame.frameBase = frameBase;

    static DebugDwarfVariableView view = {};
    TEST_CHECK(DebugDwarfInspectVariables(&mapper, frame, readMemory, &memory, &view));
    const DebugDwarfVariable* point = findVariable(mapper, view, "point");
    const DebugDwarfVariable* config = findVariable(mapper, view, "config");
    const DebugDwarfVariable* rect = findVariable(mapper, view, "rect");
    const DebugDwarfVariable* values = findVariable(mapper, view, "values");
    const DebugDwarfVariable* node = findVariable(mapper, view, "node");
    const DebugDwarfVariable* wide = findVariable(mapper, view, "wide");
    const DebugDwarfVariable* nothing = findVariable(mapper, view, "nothing");
    TEST_CHECK(point && config && rect && values && node && wide && nothing);
    TEST_CHECK(config->address != 0 && config->rawByteCount == 8);
    const uint64_t pointAddress = frameLocation(mapper, *point, frameBase);
    const uint64_t configAddress = frameLocation(mapper, *config, frameBase);
    const uint64_t rectAddress = frameLocation(mapper, *rect, frameBase);
    const uint64_t valuesAddress = frameLocation(mapper, *values, frameBase);
    const uint64_t nodeAddress = frameLocation(mapper, *node, frameBase);
    const uint64_t nothingAddress = frameLocation(mapper, *nothing, frameBase);

    put32(&memory, memberAddress(mapper, pointAddress, point->typeDieOffset, "x"), 10);
    put32(&memory, memberAddress(mapper, pointAddress, point->typeDieOffset, "y"), 20);
    const DebugDwarfMemberInfo origin = memberNamed(mapper, rect->typeDieOffset, "origin");
    const uint64_t originAddress = rectAddress + static_cast<uint64_t>(origin.byteOffset);
    put32(&memory, memberAddress(mapper, originAddress, origin.typeDieOffset, "x"), 10);
    put32(&memory, memberAddress(mapper, originAddress, origin.typeDieOffset, "y"), 20);
    put32(&memory, memberAddress(mapper, rectAddress, rect->typeDieOffset, "width"), 100);
    put32(&memory, memberAddress(mapper, rectAddress, rect->typeDieOffset, "height"), 50);
    for (uint32_t i = 0; i < 4; ++i) put32(&memory, valuesAddress + i * 4u, i + 1u);
    put32(&memory, memberAddress(mapper, configTarget, config->typeDieOffset, "enabled"), 1);
    put32(&memory, memberAddress(mapper, configTarget, config->typeDieOffset, "count"), 4);
    put32(&memory, memberAddress(mapper, nodeAddress, node->typeDieOffset, "value"), 77);
    put64(&memory, memberAddress(mapper, nodeAddress, node->typeDieOffset, "next"), nodeAddress);
    put64(&memory, configAddress, configTarget);
    put64(&memory, nothingAddress, 0);
    TEST_CHECK(DebugDwarfInspectVariables(&mapper, frame, readMemory, &memory, &view));

    TEST_CHECK(view.nodes[rect->nodeId - 1].childCount == 0);
    TEST_CHECK(DebugDwarfExpandValue(&mapper, frame, readMemory, &memory, &view, rect->nodeId));
    DebugDwarfValueNode* originNode = childByName(&view, rect->nodeId, "origin");
    DebugDwarfValueNode* widthNode = childByName(&view, rect->nodeId, "width");
    TEST_CHECK(originNode && widthNode && std::strcmp(widthNode->valueDisplay, "100") == 0);
    TEST_CHECK(DebugDwarfExpandValue(&mapper, frame, readMemory, &memory, &view, originNode->nodeId));
    DebugDwarfValueNode* xNode = childByName(&view, originNode->nodeId, "x");
    DebugDwarfValueNode* yNode = childByName(&view, originNode->nodeId, "y");
    TEST_CHECK(xNode && yNode && xNode->address == originAddress && yNode->address == originAddress + 4 &&
           std::strcmp(xNode->valueDisplay, "10") == 0 && std::strcmp(yNode->valueDisplay, "20") == 0);

    const uint32_t nodesBeforeCollapse = view.nodeCount;
    const uint32_t readsBeforeCollapse = view.targetMemoryReadCount;
    view.nodes[rect->nodeId - 1].expanded = false;
    TEST_CHECK(DebugDwarfExpandValue(&mapper, frame, readMemory, &memory, &view, rect->nodeId));
    TEST_CHECK(view.nodeCount == nodesBeforeCollapse && view.targetMemoryReadCount == readsBeforeCollapse);

    TEST_CHECK(DebugDwarfExpandValue(&mapper, frame, readMemory, &memory, &view, values->nodeId));
    TEST_CHECK(childByName(&view, values->nodeId, "[0]") &&
           std::strcmp(childByName(&view, values->nodeId, "[0]")->valueDisplay, "1") == 0 &&
           std::strcmp(childByName(&view, values->nodeId, "[2]")->valueDisplay, "3") == 0 &&
           childByName(&view, values->nodeId, "[2]")->address == valuesAddress + 8);
    TEST_CHECK(DebugDwarfExpandValue(&mapper, frame, readMemory, &memory, &view, config->nodeId));
    DebugDwarfValueNode* enabled = childByName(&view, config->nodeId, "enabled");
    DebugDwarfValueNode* count = childByName(&view, config->nodeId, "count");
    if (!enabled || !count || std::strcmp(enabled ? enabled->valueDisplay : "", "true") != 0 ||
        std::strcmp(count ? count->valueDisplay : "", "4") != 0) {
        TEST_CHECK(false);
    }

    TEST_CHECK(DebugDwarfExpandValue(&mapper, frame, readMemory, &memory, &view, node->nodeId));
    DebugDwarfValueNode* next = childByName(&view, node->nodeId, "next");
    TEST_CHECK(next && next->expandable);
    const uint32_t readsBeforeCycle = view.targetMemoryReadCount;
    TEST_CHECK(DebugDwarfExpandValue(&mapper, frame, readMemory, &memory, &view, next->nodeId));
    TEST_CHECK(view.targetMemoryReadCount == readsBeforeCycle && next->childCount == 1 &&
           std::strcmp(view.nodes[next->childNodeIds[0] - 1].valueDisplay, "<cycle>") == 0);

    TEST_CHECK(DebugDwarfExpandValue(&mapper, frame, readMemory, &memory, &view, wide->nodeId));
    TEST_CHECK(view.nodes[wide->nodeId - 1].childCount == kDebugDwarfMaxValueChildren &&
           view.nodes[wide->nodeId - 1].truncated);

    const uint32_t readsBeforeNull = view.targetMemoryReadCount;
    TEST_CHECK(DebugDwarfExpandValue(&mapper, frame, readMemory, &memory, &view, nothing->nodeId));
    TEST_CHECK(view.targetMemoryReadCount == readsBeforeNull &&
           std::strcmp(view.nodes[nothing->nodeId - 1].valueDisplay, "nullptr") == 0);

    uint32_t typeDieCount = 0;
    uint32_t aggregateDieCount = 0;
    uint32_t memberDieCount = 0;
    for (uint32_t i = 0; i < mapper.debugInfoDieCount; ++i) {
        const uint16_t tag = mapper.dies[i].tag;
        if (tag == 0x13 || tag == 0x02 || tag == 0x17 || tag == 0x04 || tag == 0x01 || tag == 0x0f ||
            tag == 0x16 || tag == 0x26 || tag == 0x35 || tag == 0x24 || tag == 0x21)
            ++typeDieCount;
        if (tag == 0x13 || tag == 0x02 || tag == 0x17) ++aggregateDieCount;
        if (tag == 0x0d) ++memberDieCount;
    }
    std::cout << "Phase10 evidence: debugInfoBytes=" << mapper.debugInfoSectionBytes
              << " abbrevBytes=" << mapper.debugAbbrevSectionBytes
              << " typeDies=" << typeDieCount
              << " aggregateDies=" << aggregateDieCount
              << " memberDies=" << memberDieCount
              << " rootVariables=" << view.variableCount
              << " materializedNodes=" << view.nodeCount
              << " targetMemoryReads=" << view.targetMemoryReadCount << "\n";
    std::cout << "Phase10 addresses: rect=0x" << std::hex << rectAddress
              << " originX=0x" << originAddress
              << " originY=0x" << (originAddress + 4)
              << " width=0x" << (rectAddress + 8)
              << " values=0x" << valuesAddress
              << " values2=0x" << (valuesAddress + 8)
              << " configLocation=0x" << configAddress
              << " configTarget=0x" << configTarget
              << " node=0x" << nodeAddress << std::dec << "\n";

    put64(&memory, configAddress, 0x740000);
    TEST_CHECK(DebugDwarfInspectVariables(&mapper, frame, readMemory, &memory, &view));
    const DebugDwarfVariable* invalidConfig = findVariable(mapper, view, "config");
    TEST_CHECK(invalidConfig && DebugDwarfExpandValue(&mapper, frame, readMemory, &memory, &view,
                                                  invalidConfig->nodeId));
    TEST_CHECK(std::strcmp(view.nodes[invalidConfig->nodeId - 1].valueDisplay, "<unreadable>") == 0);

    put64(&memory, configAddress, 0x0001000000000000ull);
    TEST_CHECK(DebugDwarfInspectVariables(&mapper, frame, readMemory, &memory, &view));
    const DebugDwarfVariable* nonCanonicalConfig = findVariable(mapper, view, "config");
    TEST_CHECK(nonCanonicalConfig && !view.nodes[nonCanonicalConfig->nodeId - 1].expandable);
    const uint32_t readsBeforeNonCanonical = view.targetMemoryReadCount;
    TEST_CHECK(DebugDwarfExpandValue(&mapper, frame, readMemory, &memory, &view,
                                 nonCanonicalConfig->nodeId));
    TEST_CHECK(view.targetMemoryReadCount == readsBeforeNonCanonical &&
           std::strcmp(view.nodes[nonCanonicalConfig->nodeId - 1].valueDisplay, "<unreadable>") == 0);

    DebugDwarfFrameContext wrongOwner = frame;
    wrongOwner.processId = 43;
    TEST_CHECK(!DebugDwarfExpandValue(&mapper, wrongOwner, readMemory, &memory, &view, invalidConfig->nodeId));
    DebugDwarfFrameContext stale = frame;
    stale.stopGeneration = 6;
    TEST_CHECK(!DebugDwarfExpandValue(&mapper, stale, readMemory, &memory, &view, rect->nodeId));

    std::cout << "Developer Studio structured variables test PASS\n";
    return 0;
}
