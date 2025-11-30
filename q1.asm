.data
msg:   .asciiz "enter integer:"
even:  .asciiz "\nNumber is even"
odd:   .asciiz "\nNumber is odd"

.text
.globl main
main:
    # print prompt
    li   $v0, 4
    la   $a0, msg
    syscall

    # read integer
    li   $v0, 5
    syscall        # result in $v0

    # check LSB for odd/even
    andi $t0, $v0, 1    # t0 = v0 & 1
    li   $v0, 4         # prepare for print-string syscall
    beq  $t0, $zero, print_even

    # odd branch
    la   $a0, odd
    syscall
    j    done

print_even:
    la   $a0, even
    syscall

done:
    li   $v0, 10
    syscall
