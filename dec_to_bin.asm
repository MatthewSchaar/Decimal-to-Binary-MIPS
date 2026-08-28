# =====================================================================
#  Decimal to Binary  -  MIPS32 MARS
#  Name: Matthew Schaar
#  Date: 9/25/24
#  Description: Read a decimal integer and display it as a 32 bit
#               two's complement binary value, in hex, in minimal
#               width binary, and broken out byte by byte.
# =====================================================================

        .data
        .align 2
hexdig:     .asciiz "0123456789ABCDEF"
nl:         .asciiz "\n"
sp3:        .asciiz "   "
sp4:        .asciiz "    "
sp5:        .asciiz "     "

hdr1:       .asciiz "+-------------------------------------------+\n"
hdr2:       .asciiz "|     D E C I M A L   T O   B I N A R Y     |\n"
hdr3:       .asciiz "|  Name: Matthew Schaar                     |\n"
hdr4:       .asciiz "|  Date: 9/25/24                            |\n"
hdr5:       .asciiz "|  Converts a decimal value to its 32 bit   |\n"
hdr6:       .asciiz "|  two's complement binary form.            |\n"

ask_num:    .asciiz "\nEnter a decimal number: "

lbl_dec:    .asciiz "\n  decimal : "
lbl_hex:    .asciiz "\n  hex     : "
lbl_bin:    .asciiz "\n  binary  : "
lbl_cmp:    .asciiz "\n  compact : "

tbl_hd:     .asciiz "\n byte    bits        hex     dec\n"
tbl_sep:    .asciiz " ----    --------    ----    ---\n"

note_neg:   .asciiz "\n  The value is negative, so the bits shown are its\n  two's complement representation.\n"
note_end:   .asciiz "\n  Bit 31 is on the left, bit 0 on the right.\n"

# =====================================================================
        .text
        .globl main

main:
        # ---------------- banner ----------------
        li      $v0, 4
        la      $a0, hdr1
        syscall
        li      $v0, 4
        la      $a0, hdr2
        syscall
        li      $v0, 4
        la      $a0, hdr3
        syscall
        li      $v0, 4
        la      $a0, hdr4
        syscall
        li      $v0, 4
        la      $a0, hdr5
        syscall
        li      $v0, 4
        la      $a0, hdr6
        syscall
        li      $v0, 4
        la      $a0, hdr1
        syscall

        # ---------------- read the number ----------------
        li      $v0, 4
        la      $a0, ask_num
        syscall
        li      $v0, 5                  # read integer
        syscall
        move    $s0, $v0                # $s0 holds the value for the rest of main

        # ---------------- summary block ----------------
        li      $v0, 4
        la      $a0, lbl_dec
        syscall
        li      $v0, 1
        move    $a0, $s0
        syscall

        li      $v0, 4
        la      $a0, lbl_hex
        syscall
        move    $a0, $s0
        jal     print_hex32

        li      $v0, 4
        la      $a0, lbl_bin
        syscall
        move    $a0, $s0
        jal     print_word_bits         # 32 bits, spaced every byte

        li      $v0, 4
        la      $a0, lbl_cmp
        syscall
        move    $a0, $s0
        jal     print_compact           # leading zeros stripped

        li      $v0, 4
        la      $a0, nl
        syscall

        bgez    $s0, table              # only note two's complement when needed
        li      $v0, 4
        la      $a0, note_neg
        syscall

        # ---------------- per byte breakdown ----------------
table:
        li      $v0, 4
        la      $a0, tbl_hd
        syscall
        li      $v0, 4
        la      $a0, tbl_sep
        syscall

        li      $s1, 3                  # byte index, 3 is the most significant
byte_row:
        bltz    $s1, rows_done

        sll     $t0, $s1, 3             # shift amount = index * 8
        srlv    $t1, $s0, $t0
        andi    $s2, $t1, 0xFF          # $s2 = this byte

        li      $v0, 4
        la      $a0, sp3
        syscall
        li      $v0, 1
        move    $a0, $s1
        syscall

        li      $v0, 4
        la      $a0, sp5
        syscall
        move    $a0, $s2
        jal     print_byte_bits

        li      $v0, 4
        la      $a0, sp4
        syscall
        move    $a0, $s2
        jal     print_hex8

        li      $v0, 4
        la      $a0, sp4
        syscall
        move    $a0, $s2
        jal     print_dec3

        li      $v0, 4
        la      $a0, nl
        syscall

        addi    $s1, $s1, -1
        j       byte_row

rows_done:
        li      $v0, 4
        la      $a0, note_end
        syscall

exit:
        li      $v0, 10
        syscall

# =====================================================================
#  print_word_bits : $a0 = value.  Prints all 32 bits, most significant
#  first, with a space between each group of eight.
# =====================================================================
print_word_bits:
        move    $t8, $a0
        li      $t7, 32                 # bits remaining
pwb_loop:
        beq     $t7, $zero, pwb_done
        srl     $t6, $t8, 31            # isolate the top bit
        addi    $t6, $t6, 48            # '0' or '1'
        li      $v0, 11
        move    $a0, $t6
        syscall
        sll     $t8, $t8, 1
        addi    $t7, $t7, -1
        beq     $t7, $zero, pwb_done    # no trailing space
        andi    $t5, $t7, 7
        bne     $t5, $zero, pwb_loop    # not on a byte boundary
        li      $v0, 11
        li      $a0, 32                 # ' '
        syscall
        j       pwb_loop
pwb_done:
        jr      $ra

# =====================================================================
#  print_byte_bits : $a0 = byte value.  Prints exactly 8 bits.
# =====================================================================
print_byte_bits:
        andi    $t8, $a0, 0xFF
        li      $t7, 8
pbb_loop:
        beq     $t7, $zero, pbb_done
        srl     $t6, $t8, 7
        andi    $t6, $t6, 1
        addi    $t6, $t6, 48
        li      $v0, 11
        move    $a0, $t6
        syscall
        sll     $t8, $t8, 1
        andi    $t8, $t8, 0xFF
        addi    $t7, $t7, -1
        j       pbb_loop
pbb_done:
        jr      $ra

# =====================================================================
#  print_compact : $a0 = value.  Prints the binary form with leading
#  zeros removed.  Zero prints as a single 0.
# =====================================================================
print_compact:
        move    $t8, $a0
        beq     $t8, $zero, pc_zero
        li      $t7, 32
pc_skip:
        srl     $t6, $t8, 31
        bne     $t6, $zero, pc_out      # found the highest set bit
        sll     $t8, $t8, 1
        addi    $t7, $t7, -1
        j       pc_skip
pc_out:
        beq     $t7, $zero, pc_done
        srl     $t6, $t8, 31
        addi    $t6, $t6, 48
        li      $v0, 11
        move    $a0, $t6
        syscall
        sll     $t8, $t8, 1
        addi    $t7, $t7, -1
        j       pc_out
pc_done:
        jr      $ra
pc_zero:
        li      $v0, 11
        li      $a0, 48                 # '0'
        syscall
        jr      $ra

# =====================================================================
#  print_hex32 : $a0 = value, prints 0xNNNNNNNN
# =====================================================================
print_hex32:
        move    $t8, $a0
        li      $v0, 11
        li      $a0, 48                 # '0'
        syscall
        li      $v0, 11
        li      $a0, 120                # 'x'
        syscall
        la      $t9, hexdig
        li      $t7, 8                  # eight nibbles
ph32_loop:
        beq     $t7, $zero, ph32_done
        srl     $t6, $t8, 28
        andi    $t6, $t6, 0xF
        add     $t6, $t6, $t9
        lb      $a0, 0($t6)
        li      $v0, 11
        syscall
        sll     $t8, $t8, 4
        addi    $t7, $t7, -1
        j       ph32_loop
ph32_done:
        jr      $ra

# =====================================================================
#  print_hex8 : $a0 = byte value, prints 0xNN
# =====================================================================
print_hex8:
        andi    $t8, $a0, 0xFF
        li      $v0, 11
        li      $a0, 48
        syscall
        li      $v0, 11
        li      $a0, 120
        syscall
        la      $t9, hexdig
        srl     $t6, $t8, 4
        add     $t6, $t6, $t9
        lb      $a0, 0($t6)
        li      $v0, 11
        syscall
        andi    $t6, $t8, 0xF
        add     $t6, $t6, $t9
        lb      $a0, 0($t6)
        li      $v0, 11
        syscall
        jr      $ra

# =====================================================================
#  print_dec3 : $a0 = value 0 to 255, printed right aligned in three
#  columns so the table stays square.
# =====================================================================
print_dec3:
        move    $t7, $a0
        li      $t8, 100
        bge     $t7, $t8, pd3_print
        li      $v0, 11
        li      $a0, 32                 # ' '
        syscall
        li      $t8, 10
        bge     $t7, $t8, pd3_print
        li      $v0, 11
        li      $a0, 32
        syscall
pd3_print:
        li      $v0, 1
        move    $a0, $t7
        syscall
        jr      $ra
