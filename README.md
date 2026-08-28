# Decimal to Binary Converter - Program Report

**Source file:** dec_to_bin.asm  
**Author:** Matthew Schaar  
**Platform:** MIPS32 assembly, written for the MARS simulator  
**Original date:** 25 September 2024

---

## Purpose:

This program accepts a decimal integer from the user and displays it in binary. It exists to make the internal representation of a number visible. The same value is shown four different ways, so that the relationship between decimal, hexadecimal, and binary becomes clear. Number base conversion is a common starting point in assembly, and this implementation adds to the number of binary representations the user is able to view.

---

## What the program does:

After printing an identifying banner, the program asks for a decimal number and then reports it four ways.

The first is hexadecimal, which compresses the same information into eight characters and is the fastest way to verify a long bit pattern by eye. The second is the full thirty-two bit binary form, with a space inserted between each group of eight bits so that byte boundaries are visible at a glance. The third is the minimal-width binary form with leading zeros removed, which is what a person usually means when they ask what a number looks like in binary. The fourth is a table breaking the value into its four constituent bytes, each shown in binary, hexadecimal, and decimal on the same row.

For an input of three hundred sixty-five, the output reads:

```
decimal : 365
hex     : 0x0000016D
binary  : 00000000 00000000 00000001 01101101
compact : 101101101

byte    bits        hex     dec
  3     00000000    0x00      0
  2     00000000    0x00      0
  1     00000001    0x01      1
  0     01101101    0x6D    109
```

Negative input also produces a short explanatory note before the table, pointing out that the bits shown are the two's complement representation.

---

## Design decisions:

### Building the output from the top down

The conventional approach to base conversion repeatedly divides or shifts the number rightward, extracting the lowest digit each time. This produces the answer backwards, so it must be written into a memory buffer from the last position toward the first, and a second pass is then required to pad the front of the buffer with the leading zeros that the loop never reached.

This program inverts that. It examines the highest bit, prints it, shifts the value one position to the left, and repeats thirty-two times. Because the bits are produced in the order they are to be read, no buffer is needed at all. Each character goes straight to the console as it is computed. Converting a bit to a printable character is a matter of addition. Since, the character zero has the numeric code forty-eight and the character one has forty-nine, so adding forty-eight to a bit value produces the corresponding character.

### One loop for all four bytes

This program works out the shift distance from the byte index, multiplying it by eight with another shift, and uses the variable-shift instruction to apply it. One loop body serves all four bytes. The variable form is needed because an ordinary shift can only move a value by the amount written into it when it was assembled.

### Keeping columns aligned

Byte values range from one to three digits in decimal, which would cause the rightmost column of the table to jag. A short routine pads each value with the appropriate number of leading spaces before printing it, so the column stays square regardless of the values displayed.

---

## Correctness considerations

The full-width display handles zero without special treatment, printing thirty-two zeros. The minimal-width display cannot, because its logic is to skip forward until it finds the highest bit that is set, and zero has none so the search would run off the end. Zero is therefore intercepted before that loop begins and printed as a single digit. Also, the bit-extraction loops use the logical right shift, which fills vacated positions from the left with zeros. This is what makes the two's complement display correct. Substituting the arithmetic right shift, which fills with copies of the sign bit, would cause a negative value to remain permanently nonzero no matter how many times it was shifted, and the loop's termination test would never be satisfied.

---

## Limitations

The display is fixed at thirty-two bits so extending to sixty-four would require either a sixty-four bit target or splitting the value across two registers and threading that split through every routine. Next, the simulator's integer-read facility halts the program on non-numeric input or on a value outside the signed thirty-two bit range. This happens inside the system call itself, before control returns, so the program has no opportunity to catch the condition and offer a retry. Lastly, only the signed interpretation is shown so a value of all ones is reported as negative one, which is correct when the bits are read as a signed quantity, but the same pattern represents four billion two hundred ninety-four million and change when read as unsigned. Displaying both would require extracting decimal digits manually, since the simulator's integer-printing call assumes a signed value.

---
