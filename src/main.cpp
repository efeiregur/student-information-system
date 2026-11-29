// Student Information System - entry point
// Week 1: skeleton. Commands are implemented in Week 3.
#include <iostream>
#include <string>

static void printUsage() {
    std::cout << "Usage: sis <command> [options]\n"
              << "Commands:\n"
              << "  add     --id <id> --name <name> --surname <surname> --dept <dept> --email <email>\n"
              << "  list\n"
              << "  update  --id <id> [--name ..] [--surname ..] [--dept ..] [--email ..]\n"
              << "  delete  --id <id>\n";
}

int main(int argc, char* argv[]) {
    if (argc < 2) {
        printUsage();
        return 1;
    }
    const std::string command = argv[1];
    std::cout << "Command '" << command << "' is not implemented yet.\n";
    return 0;
}
