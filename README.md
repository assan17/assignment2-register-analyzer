# Assignment 2

**Student:** Serikbek Assanali, IT2607
**Course:** Assembly Programming
**Source file:** `src/register_analyzer.asm`

---

## A. Project Overview

In this assignment I wrote a NASM x86-64 program, the Register and Memory Operations Analyzer. Its purpose is to create, run and see what is inside the registers, what is stored in memory and which flags are set after each operation.

The program does four things:

1. Registers. Loads variables of different sizes into registers and shows how RAX, EAX, AX, AH and AL are connected.
2. Addressing modes. Reads elements of a 64-bit array using direct, register indirect, based-indexed and displacement addressing, and saves every value into its own variable in `.bss`.
3. Processor flags. Runs three arithmetic operations that set ZF, CF, SF and OF.
4. Bitwise operations. Does and,or,not,xor on two bytes and stores the results in memory.

I checked all the values in the debug mode in SASM.

---

## B. Register Organization

### General-purpose registers

x86-64 has 16 general-purpose registers, in my program RAX, RBX, RCX and RDX are used for calculations, and RBX is also used as a base register that holds the address of the array.

### Register sizes and relationships

Each 64-bit register has smaller parts that are not separate registers, just names for the lower bits of the same register:

| 64-bit | 32-bit (bits 0–31) | 16-bit (bits 0–15) | 8-bit high (bits 8–15) | 8-bit low (bits 0–7) |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

In Task 1 this is already visible. RAX first gets `value_a` = 100 (0x64), then `mov al, [byte_data]` replaces only the lowest byte, so RAX becomes 0x3A. `mov dx, [word_data]` puts 0x1234 into the low 16 bits of RDX and does not touch the rest.

![Register assignment](docs/screenshots/01_register_assignment.png)

### The RAX experiment

| Step | Instruction | RAX after the step |
|---|---|---|
| 1 | `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` |
| 2 | `mov al, 0x55` | `0x123456789ABCDE55` |
| 3 | `mov ax, 0x1122` | `0x123456789ABC1122` |
| 4 | `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` |

After step 1: EAX = `0x9ABCDEF0`, AX = `0xDEF0`, AH = `0xDE`, AL = `0xF0`.

Writing to AL changes only the last byte and writing to AX changes only the last 2 bytes, everything above stays the same. Writing to EAX is different, the upper 32 bits of RAX become zero. This is a rule of x86-64. If we write movzx for AL and AX it would also set zero above it.

![RAX initial](docs/screenshots/02_rax_initial.png)
![After AL](docs/screenshots/03_after_al.png)
![After AX](docs/screenshots/04_after_ax.png)
![After EAX](docs/screenshots/05_after_eax.png)

### Special-purpose registers

| Register | Purpose |
|---|---|
| RIP | Address of the next instruction. |
| RFLAGS | Flags that show the result of the last operation (ZF, CF, SF, OF). |
| RSP | Points to the top of the stack. |
| RBP | Points to the base of the current stack frame. |
| CS | Code segment. |
| DS | Data segment. |
| SS | Stack segment. |
| ES | Extra data segment. |

![Special registers](docs/screenshots/06b_special_registers.png)

RAX, RBX, RCX and RDX are used for normal calculations. RIP, RFLAGS, RSP and the segment registers have special jobs, so we do not use them for calculations. RBP is usually used to work with the stack.

How RIP changes ? RIP holds the address of the next instruction. After each instruction, RIP moves forward by the size of that instruction. In screenshots 02–05 you can see RIP grow after every F10 step. RSP did not change because the program does not use the stack, and RFLAGS changed only after arithmetic and logic instructions.

---

## C. Addressing Modes

### Register and immediate addressing

```nasm
mov rax, rbx        ; destination: rax, source: rbx (register)
mov rcx, 100        ; destination: rcx, source: 100 (immediate)
mov rdx, 0x1234     ; destination: rdx, source: 0x1234 (immediate)
```

In NASM the first operand is the destination and the second is the source. A register operand takes the value from a register. An immediate operand is a constant written in the instruction, so it can only be a source.

### Memory addressing

The array is `numbers dq 10, 20, 30, 40, 50`. Each element is 8 bytes. So element `i` is at `numbers + i*8`.

The CPU finds the address with this formula.

```
address = base + index * scale + displacement
```

- base is a register with the start address. Here it is RBX.
- index is a register with the element number. Here it is RCX.
- scale is the size of one element. Here it is 8.
- displacement is a fixed number added to the address.

| Mode | Instruction | Address | Value | Stored in |
|---|---|---|---|---|
| Direct | `mov rax, [numbers]` | `numbers` | 10 | `first_direct` |
| Register indirect | `mov rax, [rbx]` | `rbx` | 10 | `first_indirect` |
| Based-indexed | `mov rax, [rbx + rcx*8]`, rcx = 2 | `rbx + 16` | 30 | `third_indexed` |
| Displacement | `mov rax, [rbx + 8]` | `rbx + 8` | 20 | `second_elem` |
| Displacement + index | `mov rax, [rbx + rcx*8 + 8]`, rcx = 1 | `rbx + 16` | 30 | `third_elem` |
| Displacement + index | `mov rax, [rbx + rcx*8 + 16]`, rcx = 2 | `rbx + 32` | 50 | `fifth_elem` |

I load the array address with `lea rbx, [rel numbers]`. LEA puts the address into the register. It does not read the value from memory. `rel` is needed for 64-bit Windows.

In direct addressing the address is the label. In register indirect addressing the address is in a register. Based-indexed adds the index times the element size. Displacement adds a fixed number to the address.

![Addressing memory](docs/screenshots/06_addressing_memory.png)

## D. Processor Flags

| Flag | Name | Meaning |
|---|---|---|
| ZF | Zero Flag | 1 if the result is zero |
| CF | Carry Flag | 1 if an unsigned result has a carry or a borrow |
| SF | Sign Flag | 1 if the top bit of the result is 1 |
| OF | Overflow Flag | 1 if a signed result is too big for the register |

### Results from the debugger

| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| 25 - 25 | 0 | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

25 - 25. The result is 0. So ZF = 1. There is no borrow and no overflow. The top bit is 0. So CF, SF and OF are 0.

![ZF](docs/screenshots/07_zf.png)

3 - 5 in AX. 3 is smaller than 5. So the CPU needs a borrow. That is why CF = 1. The result is 0xFFFE. As a signed number it is -2. This answer is correct, so OF = 0. The top bit of 0xFFFE is 1. So SF = 1.

![CF and SF](docs/screenshots/08_cf_sf.png)

127 + 1 in AL. 127 is the biggest positive signed 8-bit number. 127 + 1 gives 0x80. As a signed number 0x80 is -128. The answer 128 does not fit in a signed byte. So OF = 1. The top bit is 1, so SF = 1. As an unsigned number 128 fits in 8 bits. So there is no carry and CF = 0.

![OF](docs/screenshots/09_of.png)

### Signed overflow vs unsigned carry

The CPU does not know if a number is signed or unsigned. It sets both flags. CF is for unsigned numbers. OF is for signed numbers. The programmer chooses which flag to check. This is why each operation gives different flags. 25 - 25 gives zero. 3 - 5 is wrong only for unsigned numbers, so CF = 1. 127 + 1 is wrong only for signed numbers, so OF = 1.

SASM also shows IF, PF and AF. These flags are not part of this task. The flags I saw match the table.

MOV does not change flags. So I stopped right after each arithmetic instruction to check the flags.

---

## E. Bitwise Operations

`bit_a = 0x3C`, `bit_b = 0x0F`. Every operation is done in AL, and the result is saved to memory.

| Operation | Operand A | Operand B | Result |
|---|---|---|---|
| AND | 0x3C | 0x0F | 0x0C |
| OR | 0x3C | 0x0F | 0x3F |
| XOR | 0x3C | 0x0F | 0x33 |
| NOT | 0x3C | — | 0xC3 |

In binary:

```
bit_a        0011 1100   (0x3C)
bit_b        0000 1111   (0x0F)

AND          0000 1100   (0x0C)
OR           0011 1111   (0x3F)
XOR          0011 0011   (0x33)
NOT bit_a    1100 0011   (0xC3)
```

- AND gives 1 only if both bits are 1. Only bits 2 and 3 are 1 in both numbers. So only these bits stay 1.
- OR gives 1 if at least one bit is 1. Bits 0 to 5 are 1 in the result.
- XOR gives 1 if the bits are different. Bits 0, 1, 4 and 5 are different.
- NOT flips every bit. 0 becomes 1 and 1 becomes 0.

In the screenshots RAX shows `0xFFxx`. The `FF` is AH. It stayed from 3 - 5. The bitwise result is only in AL.

AND, OR and XOR change the flags. NOT does not change any flags. It only flips bits and is not an arithmetic operation.

![AND](docs/screenshots/10_bitwise_and.png)
![OR](docs/screenshots/11_bitwise_or.png)
![XOR](docs/screenshots/12_bitwise_xor.png)
![NOT](docs/screenshots/13_bitwise_not.png)
![Results in memory](docs/screenshots/14_bitwise_memory.png)

---

## F. Instructions to Compile and Run

I used SASM on Windows in 64-bit mode.

1. Clone the repository.
   ```bash
   git clone https://github.com/assan17/assignment2-register-analyzer.git
   ```
2. Open SASM. In Settings -> Build choose x64 and NASM.
3. Open `src/register_analyzer.asm`.
4. Press Ctrl+F9 to build.
5. Press F9 to run. The program prints nothing.
6. To check the values, set breakpoints and press F5 to debug. Press F10 to go step by step. Open Show Registers and Show Memory to see the values.
---

## G. Reflection

From previous assignment I knew that RAX, EAX, AX and AL are parts of the same register. If I change one part, the whole register changes. I saw that RIP moves forward after every instruction. I could see it in the previous assignment also, but i didnt payed attention to it. I saw how to implement arrays. An array is a start address, and each element is found by adding index times size. It is like a[i] in C++.

Flags are important because they show the result of the last operation. Jumps and conditions use them. Bitwise operations are useful for masks, for setting or clearing bits, for checking if a number is even, and for making a register zero with XOR. The hardest part for me was the debugger. I didnt understand how to use breakpoints so i decided to press F10 and go line by line even if it was slower. I also had to check the flags right after each operation.


---
