#include <systemc>
#include "bus/bus.h"
#include "memory/memory.h"
#include "core/iss.h"
#include "uart/uart.h"
using namespace sc_core;

int sc_main(int argc, char* argv[]) {
    #include <fstream>
#include <vector>

BUS bus("bus");
MEMORY memory("memory");
CPU cpu("cpu", MEM_BASE);
UART uart("uart");
cpu.socket.bind(bus.target_socket);
bus.initiator_socket_mem.bind(memory.socket);
bus.initiator_socket_uart.bind(uart.socket);

 std::ifstream f("build/hello.bin", std::ios::binary);
std::vector<uint8_t> prog((std::istreambuf_iterator<char>(f)),
                           std::istreambuf_iterator<char>());

if (prog.empty()) {
    std::cerr << "ERROR: build/hello.bin not found or empty\n";
    return 1;
}
std::cerr << "Loaded " << prog.size() << " bytes\n";
memory.load(0, prog.data(), prog.size());   

sc_start(10000000, SC_NS);  
return 0;

}