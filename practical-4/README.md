# Practical 4: StarCore-1 processor

A 16-bit processor designed in Verilog and tested in simulation with Icarus Verilog. It finishes every instruction in a single clock cycle.

![Waveform of the processor running its test program](images/waveform.png)

*The first pass through the test program in GTKWave, showing each instruction and its result.*

The course project later extended this processor to run encrypted programs. That version is in [starcore-secure-boot](https://github.com/Rtr5880/starcore-secure-boot).

## Design

| | |
| --- | --- |
| Word size | 16 bits, for both data and instructions |
| Registers | 8, each 16 bits wide |
| Instruction memory | 16 words, read only |
| Data memory | 8 words |
| Instructions | 13, plus one opcode reserved for a co-processor |
| Clock cycles per instruction | 1 |

Instructions and data are kept in separate memories, known as a Harvard architecture, so the processor can fetch an instruction and use data in the same cycle.

<img src="images/architecture.png" alt="Block diagram of the StarCore-1 processor" width="560">

### Modules

| Module | What it does |
| --- | --- |
| `ALU` | Does the arithmetic and logic, and reports when a result is zero |
| `ALU_Control` | Tells the ALU which operation to do |
| `GPR` | The eight registers, with two read ports and one write port |
| `InstructionMemory` | Holds the program |
| `DataMemory` | Holds the data |
| `ControlUnit` | Turns each opcode into control signals |
| `Datapath` | Connects the parts and works out the address of the next instruction |
| `StarCore1` | The complete processor |

### Instruction set

| Opcode | Instruction | What it does |
| --- | --- | --- |
| `0000` | `LD` | Loads from data memory |
| `0001` | `ST` | Stores to data memory |
| `0010` | `ADD` | Adds |
| `0011` | `SUB` | Subtracts |
| `0100` | `INV` | Inverts every bit |
| `0101` | `SHL` | Shifts left |
| `0110` | `SHR` | Shifts right |
| `0111` | `AND` | Bitwise AND |
| `1000` | `OR` | Bitwise OR |
| `1001` | `SLT` | Gives 1 if the first value is less than the second, otherwise 0 |
| `1010` | Reserved | Kept for a co-processor |
| `1011` | `BEQ` | Branches if two registers are equal |
| `1100` | `BNE` | Branches if two registers are not equal |
| `1101` | `JMP` | Jumps to an address |

## Testing

Each module has its own testbench with automatic pass or fail checks, and a final testbench runs a complete program on the whole processor. All 144 checks pass.

| Testbench | Checks |
| --- | ---: |
| ALU | 27 |
| Registers | 13 |
| Instruction memory | 15 |
| Data memory | 26 |
| ALU control | 42 |
| Control unit | 15 |
| Full processor | 6 |

The first pass through that program, with 1 and 2 at the start of data memory:

| Address | Instruction | Assembly | Result |
| --- | --- | --- | --- |
| `0000` | `0400` | `LD R0, 0(R2)` | R0 = 1 |
| `0002` | `0441` | `LD R1, 1(R2)` | R1 = 2 |
| `0004` | `2050` | `ADD R2, R0, R1` | R2 = 3 |
| `0006` | `1280` | `ST R2, 0(R1)` | Memory word 2 = 3 |
| `0008` | `3050` | `SUB R2, R0, R1` | R2 = `FFFF`, which is -1 |
| `000A` | `7050` | `AND R2, R0, R1` | R2 = 0 |
| `000C` | `8050` | `OR R2, R0, R1` | R2 = 3 |
| `000E` | `9050` | `SLT R2, R0, R1` | R2 = 1 |
| `0010` | `2000` | `ADD R0, R0, R0` | R0 = 2 |
| `0012` | `B041` | `BEQ R0, R1, 1` | Equal, so it skips address `0014` |
| `0016` | `D000` | `JMP 0` | Goes back to the start |

Address `0014` holds `BNE R0, R1, 0`, which runs from the second pass onwards, when R0 and R1 are no longer equal.

The program repeats until the simulation ends after 64 clock cycles, with R0 = `0002`, R1 = `0003`, R2 = `FFFF`, R3 = `0000`, memory word 2 = `0003` and memory word 3 = `0005`.

## Run it

You need [Icarus Verilog](https://steveicarus.github.io/iverilog/) and `make`. [GTKWave](https://gtkwave.sourceforge.net/) is optional, for viewing waveforms. On Ubuntu or WSL:

```bash
sudo apt install iverilog make gtkwave
```

Then, in this folder:

| Command | What it does |
| --- | --- |
| `make all` | Runs every testbench |
| `make integration` | Runs the program on the full processor and prints every cycle |
| `make alu`, `gpr`, `imem`, `dmem`, `aluctrl` or `ctrl` | Tests one module |
| `make waves` | Opens the last full-processor waveform |
| `make clean` | Deletes the build and waveform files |

The program is in `test/test.prog` and the starting data is in `test/test.data`, with one 16-bit binary value on each line. If you change them, update the expected values in the testbenches too.

### About the code

The module outlines and testbench templates come from the course. Some of the final files were lost, so `ALU.v`, `ALU_Control.v` and `Datapath.v` were completed from earlier drafts. The ALU, data memory and control unit testbenches, the test program and the Makefile come from [starcore-secure-boot](https://github.com/Rtr5880/starcore-secure-boot), which was built on this practical. The processor gives the same results as the original.

## Strengths and limits

- **Simple and predictable.** There is no pipeline, so there are no hazards to handle, and every instruction takes the same time. Branches and jumps cost nothing extra.
- **The slowest instruction sets the clock speed.** A load has to pass through instruction memory, the registers, the ALU and data memory in one cycle, and every other instruction has to wait that long too.
- **Small memories.** There is room for 16 instructions and 8 data words, and constants are limited to 6 bits.
- **Simulation only.** The design wasn't run on an FPGA.

The next steps would be a five-stage pipeline, larger memories, and a co-processor using the reserved opcode.
