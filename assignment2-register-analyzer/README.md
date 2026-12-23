Assignment 2: Register and Memory Operations Analyzer
Student: Mariyam Khalifa
GRoup: IT-2606
A. Project Overview

This NASM x86-64 program explores how the processor works with registers, memory, flags and individual bits. It prints nothing: every result is inspected with the SASM debugger. It covers register sizes, addressing modes, the ZF, CF, SF and OF flags, and the AND, OR, XOR and NOT operations.

B. Register Organization
General-purpose registers

RAX, RBX, RCX and RDX hold data, addresses and intermediate results. Some have conventional roles: RAX (accumulator, return value), RBX (base), RCX (counter), RDX (data).

64-bit	32-bit (bits 0–31)	16-bit (0–15)	high 8-bit (8–15)	low 8-bit (0–7)
RAX	EAX	AX	AH	AL
RBX	EBX	BX	BH	BL
RCX	ECX	CX	CH	CL
RDX	EDX	DX	DH	DL

The smaller registers are not separate storage; they are parts of the 64-bit register.

Step	RAX	EAX	AX	AH	AL
mov rax, 0x123456789ABCDEF0	0x123456789ABCDEF0	0x9ABCDEF0	0xDEF0	0xDE	0xF0
mov al, 0x55	0x123456789ABCDE55	0x9ABCDE55	0xDE55	0xDE	0x55
mov ax, 0x1122	0x123456789ABC1122	0x9ABC1122	0x1122	0x11	0x22
mov eax, 0xAABBCCDD	0x00000000AABBCCDD	0xAABBCCDD	0xCCDD	0xCC	0xDD

Writing to an 8-bit or 16-bit register keeps all other bits. Writing to a 32-bit register clears bits 32–63. This is a rule of the x86-64 architecture: the 32-bit result is zero-extended, so the processor does not have to depend on the old upper half of the register.

Note: loading byte_data into AL replaces the low byte of RAX, so RAX changes from 0x64 to 0x3A.

Special-purpose registers
Register	Role
RIP	Address of the next instruction to execute
RFLAGS	Status and control flags (ZF, CF, SF, OF and others)
RSP	Address of the top of the stack
RBP	Base of the current stack frame (can also be used as a general register)
CS	Code segment
DS	Data segment
SS	Stack segment
ES	Extra data segment

RAX, RBX, RCX and RDX are used for general calculations. RIP, RFLAGS and the segment registers have special purposes. RSP and RBP are formally general-purpose registers, but are reserved by convention for stack management. In 64-bit mode the bases of CS, DS, SS and ES are treated as zero, and the program does not modify them.

RIP increases after each instruction by the length of that instruction in bytes (instructions have different lengths). Jumps, calls and returns load a new address into it. RSP decreases by 8 after push rbx and increases by 8 after pop rbx, because the stack grows towards lower addresses.

Initial registers After AL After AX After EAX RIP, RSP, RFLAGS

C. Addressing Modes

In NASM (Intel syntax) the first operand is the destination and the second is the source.

Instruction	Mode	Destination	Source
mov rax, rbx	register	RAX	RBX
mov rcx, 100	immediate	RCX	constant 100
mov rdx, 0x1234	immediate	RDX	constant 0x1234

A register operand takes its value from a register. An immediate operand is a constant encoded inside the instruction itself.

Effective address = base + index × scale + displacement

Base: a register with the starting address (RBX).
Index: a register with the element number (RCX).
Scale: 1, 2, 4 or 8. It is 8 here because each dq element takes 8 bytes.
Displacement: a constant offset in bytes.
Mode	Operand	Calculation (A = address of numbers)	Value
Direct	[numbers]	A	10
Register indirect	[rbx]	A	10
Based-indexed	[rbx + rcx*8], RCX = 2	A + 16	30
Displacement (2nd element)	[rbx + 8]	A + 8	20
Indexed (3rd element)	[rbx + rcx*8]	A + 16	30
Indexed + displacement (5th element)	[rbx + rcx*8 + 16]	A + 32	50

lea rbx, [numbers] loads the address of the array, not its content. default rel makes label references RIP-relative.

Memory results

D. Processor Flags
ZF is 1 when the result is zero.
CF is 1 when unsigned addition carries out, or unsigned subtraction needs a borrow.
SF copies the most significant bit of the result.
OF is 1 when a signed result does not fit in the operand size.
Operation	Result	ZF	CF	SF	OF
25 − 25	0	1	0	0	0
3 − 5 (16-bit)	0xFFFE	0	1	1	0
127 + 1 (8-bit)	0x80	0	0	1	1
25 − 25: the result is zero, so ZF = 1.
3 − 5: as unsigned numbers, 3 is smaller than 5, so a borrow occurs (CF = 1). The result 0xFFFE has bit 15 set (SF = 1). As signed numbers the answer −2 is correct, so OF = 0.
127 + 1: the signed 8-bit range is −128…127. The bit pattern 0x80 means −128, so signed overflow occurs (OF = 1). As unsigned numbers 127 + 1 = 128 fits in 0…255, so CF = 0.

CF reports problems with unsigned arithmetic, OF with signed arithmetic. mov does not change these flags.

ZF CF and SF OF

E. Bitwise Operations

A = 0x3C = 0011 1100, B = 0x0F = 0000 1111

Operation	Operand A	Operand B	Result	Binary result	Rule
AND	0x3C	0x0F	0x0C	0000 1100	1 if both bits are 1
OR	0x3C	0x0F	0x3F	0011 1111	1 if at least one bit is 1
XOR	0x3C	0x0F	0x33	0011 0011	1 if the bits differ
NOT	0x3C	—	0xC3	1100 0011	inverts every bit

Bits are numbered from 0 (rightmost). AND keeps bits 2 and 3. OR sets bits 0–5. XOR leaves bits 0, 1, 4 and 5 set, where A and B differ. NOT sets bits 0, 1, 6 and 7.

AND, OR and XOR update the flags (CF and OF are cleared; ZF and SF follow the result). NOT is defined by the architecture to leave all flags unchanged: it only inverts the operand.

AND OR XOR NOT

F. Instructions to Compile and Run

Source file: src/register_analyzer.asm

Environment: SASM with NASM.

In SASM open Settings → Build, select NASM and x64.
Open src/register_analyzer.asm.
Press Build (Ctrl+F9), then Run (F9). The program prints nothing and exits normally.
To debug, set breakpoints on the lines marked [BP n] and press Debug (F5).
Enable Debug → Show registers and Show memory. Smaller registers can be read with GDB commands such as p/x $eax or p/x $al.
G. Reflection

This assignment showed me that AL, AH, AX and EAX are parts of one register, so changing a small register also changes RAX, and writing to EAX clears its upper half. Addressing modes give flexible access to memory: an address can be a fixed label, a value held in a register, or a combination of base, index, scale and displacement, which is how array elements are reached.

Flags matter because they record what happened during an operation and are the basis for conditional jumps. Bitwise operations are used for masks, permissions, setting and clearing individual bits, and simple data transformations. The main challenges were using the correct scale for 64-bit elements and checking flags before a later instruction changed them
