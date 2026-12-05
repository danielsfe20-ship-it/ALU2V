![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# ALU 2 Bits

## How it works

This project implements a **2-bit Arithmetic Logic Unit (ALU)**.

It receives two 3-bit operands (**A** and **B**) and a 2-bit operation code (**OP**) and produces a 4-bit result (**Y**) together with three status flags:

- **C** → Carry / Borrow / Overflow  
- **Z** → Zero  
- **E** → Error (division by zero)

### Operations

| OP  | Operation | Description                          |
|-----|-----------|--------------------------------------|
| 00  | ADD       | Y = A + B                            |
| 01  | SUB       | Y = A − B                            |
| 10  | MUL       | Y = (A × B)[3:0]                     |
| 11  | DIV       | Y = A / B (integer). E=1 if B=0      |

### Pin mapping

- `ui_in[2:0]` → Operand A  
- `ui_in[5:3]` → Operand B  
- `ui_in[7:6]` → Operation code  

- `uo_out[3:0]` → Result Y  
- `uo_out[4]`   → Flag C  
- `uo_out[5]`   → Flag Z  
- `uo_out[6]`   → Flag E  

## How to test

1. Set `ena = 1`
2. Place the values of A, B and OP on `ui_in`
3. Read the result and flags from `uo_out`

## External hardware

No external hardware is required.
