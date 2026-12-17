# 4-Bit Magnitude Comparator (Gate-Level Verilog)

A pure **gate-level** implementation of a 4-bit digital magnitude comparator written in Verilog HDL and verified through simulation in Xilinx Vivado. The circuit compares two unsigned 4-bit binary numbers **A** (`a3 a2 a1 a0`) and **B** (`b3 b2 b1 b0`) and drives three one-hot outputs indicating whether **A < B**, **A = B**, or **A > B**.

---

## Key Specifications

- **Modeling Style:** Structural / Gate-Level only (no behavioral `always` blocks or relational operators)
- **Module Name:** `comp` (`Design.v`)
- **Testbench Module:** `test` (`Test_Bench.v`)
- **Simulation Tool:** Xilinx Vivado
- **Total Primitive Gates:** 23 (`8 NOT`, `4 XNOR`, `9 AND`, `2 OR`)

---

## Repository Structure

```text
4_bit_comparator/
├── Design.v       # Gate-level 4-bit comparator module (comp)
├── Test_Bench.v   # Simulation testbench (test)
└── README.md      # Project documentation
```

---

## Port Description

| Signal | Direction | Bit Role | Description |
| :--- | :---: | :---: | :--- |
| `a3, a2, a1, a0` | Input | `a3` = MSB, `a0` = LSB | First 4-bit unsigned operand (**A**) |
| `b3, b2, b1, b0` | Input | `b3` = MSB, `b0` = LSB | Second 4-bit unsigned operand (**B**) |
| `l` | Output | 1-bit | High (`1`) when **A < B** |
| `e` | Output | 1-bit | High (`1`) when **A = B** |
| `g` | Output | 1-bit | High (`1`) when **A > B** |

---

## Detailed Explanation of the Program

The comparator compares inputs from **MSB (bit 3) down to LSB (bit 0)** using internal wires `ab[3:0]`, `bb[3:0]`, and `w[11:0]`.

### 1. Input Inversion (`not` gates)
Complemented versions of each input bit are generated using 8 `not` gates:
- `ab[0]..ab[3]` store `~a0..~a3` (instances `a00`–`a03`)
- `bb[0]..bb[3]` store `~b0..~b3` (instances `b00`–`b03`)

### 2. Bitwise Equality (`xnor` gates)
Four `xnor` gates check whether each bit pair matches (`1` if equal, `0` if different):
- `w[0]` = `a0` XNOR `b0`
- `w[1]` = `a1` XNOR `b1`
- `w[2]` = `a2` XNOR `b2`
- `w[3]` = `a3` XNOR `b3`

### 3. Equal Comparator (`e`)
**A = B** only when all four bit pairs are equal simultaneously. A 4-input `and` gate (`eo`) combines the XNOR outputs:
```text
e = w[3] & w[2] & w[1] & w[0]
```

### 4. Greater Than Comparator (`g`)
**A > B** if the highest-order bit position where **A** and **B** differ has `a = 1` and `b = 0`, while all higher-order bits are equal:
- `w[7]` (`g3`): `a3 & bb[3]` — bit 3 is greater
- `w[6]` (`g2`): `a2 & bb[2] & w[3]` — bit 3 equal, bit 2 greater
- `w[5]` (`g1`): `a1 & bb[1] & w[3] & w[2]` — bits 3–2 equal, bit 1 greater
- `w[4]` (`g0`): `a0 & bb[0] & w[3] & w[2] & w[1]` — bits 3–1 equal, bit 0 greater

A 4-input `or` gate (`go`) produces the final output:
```text
g = w[4] | w[5] | w[6] | w[7]
```

### 5. Less Than Comparator (`l`)
**A < B** follows the symmetric logic, checking where `b = 1` and `a = 0` while all higher-order bits match:
- `w[11]` (`l3`): `b3 & ab[3]` — bit 3 is less
- `w[10]` (`l2`): `b2 & ab[2] & w[3]` — bit 3 equal, bit 2 less
- `w[9]` (`l1`): `b1 & ab[1] & w[3] & w[2]` — bits 3–2 equal, bit 1 less
- `w[8]` (`l0`): `b0 & ab[0] & w[3] & w[2] & w[1]` — bits 3–1 equal, bit 0 less

A 4-input `or` gate (`lo`) produces the final output:
```text
l = w[8] | w[9] | w[10] | w[11]
```

### Gate Breakdown

| Section | Gate Type | Instance Names | Internal / Output Wires | Count |
| :--- | :---: | :--- | :--- | :---: |
| Inverters | `not` | `a00`–`a03`, `b00`–`b03` | `ab[3:0]`, `bb[3:0]` | 8 |
| Bit Equality | `xnor` | `e0`–`e3` | `w[3:0]` | 4 |
| Equal Output | `and` | `eo` | `e` | 1 |
| Greater Terms | `and` | `g0`–`g3` | `w[7:4]` | 4 |
| Greater Output | `or` | `go` | `g` | 1 |
| Less Terms | `and` | `l0`–`l3` | `w[11:8]` | 4 |
| Less Output | `or` | `lo` | `l` | 1 |

---

## Testbench Verification Results

`Test_Bench.v` applies six test vectors at `10 ns` intervals covering equal, greater-than, and less-than conditions at both the MSB and LSB positions:

| Time Interval | Input A (`a3..a0`) | Input B (`b3..b0`) | Decimal | `l` (A < B) | `e` (A = B) | `g` (A > B) | Result |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| `0–10 ns` | `1100` | `1100` | 12 vs 12 | `0` | `1` | `0` | Equal |
| `10–20 ns` | `1101` | `1100` | 13 vs 12 | `0` | `0` | `1` | Greater (LSB) |
| `20–30 ns` | `1011` | `1100` | 11 vs 12 | `1` | `0` | `0` | Less (bit 2) |
| `30–40 ns` | `1000` | `0111` | 8 vs 7 | `0` | `0` | `1` | Greater (MSB) |
| `40–50 ns` | `0111` | `1000` | 7 vs 8 | `1` | `0` | `0` | Less (MSB) |
| `50–60 ns` | `1010` | `1011` | 10 vs 11 | `1` | `0` | `0` | Less (LSB) |

---

## How to Run

### Using Xilinx Vivado
1. Create a new RTL project and add `Design.v` as a **Design Source**.
2. Add `Test_Bench.v` as a **Simulation Source**.
3. Click **Run Simulation → Run Behavioral Simulation** to view the waveform and `$monitor` output in the Tcl Console.

### Using Icarus Verilog (CLI)
```bash
iverilog -o comp_sim Design.v Test_Bench.v
vvp comp_sim
```

---


**Repository:** [github.com/sandeep-gowravam/4_bit_comparator](https://github.com/sandeep-gowravam/4_bit_comparator)
