#
# min_max_avg.s
# Read up to N integers (N stored in data), stop on negative input.
# Print min, max, and the average of min and max as a float.
#

.data
max_len:    .word 30
prompt1:    .asciiz "Enter up to 30 integers (negative to stop)\n"
enter_msg:  .asciiz "Enter integer: "
min_msg:    .asciiz "\nMinimum: "
max_msg:    .asciiz "\nMaximum: "
avg_msg:    .asciiz "\nAverage of min and max: "
no_input:   .asciiz "\nNo non-negative numbers entered. Exiting.\n"
two:        .float 2.0

.text
.globl main
main:
    # print initial prompt
    li   $v0,4
    la   $a0,prompt1
    syscall

    # load max length
    la   $t6, max_len
    lw   $t6, 0($t6)       # t6 = maximum length (30)

    # init counters / flags
    li   $s2, 0            # s2 = count read (initial 0)
    li   $s3, 1            # s3 = first_flag (1 means next valid input will set min/max)

read_loop:
    # check if we've read max count
    beq  $s2, $t6, after_input

    # print enter prompt
    li   $v0,4
    la   $a0,enter_msg
    syscall

    # read integer
    li   $v0,5
    syscall
    move $t0, $v0         # t0 = input value

    # if negative -> stop input
    blt  $t0, $zero, after_input

    # if first valid input: set min and max
    beq  $s3, $zero, not_first
    move $s0, $t0         # s0 = min
    move $s1, $t0         # s1 = max
    li   $s3, 0           # clear first_flag
    addi $s2, $s2, 1
    j    read_loop

not_first:
    # update min
    slt  $t1, $t0, $s0    # t1 = 1 if input < min
    beq  $t1, $zero, check_max
    move $s0, $t0         # new min

check_max:
    # update max
    slt  $t2, $s1, $t0    # t2 = 1 if max < input
    beq  $t2, $zero, cont_loop
    move $s1, $t0         # new max

cont_loop:
    addi $s2, $s2, 1
    j    read_loop

after_input:
    # if no valid input (count == 0) -> print message and exit
    beq  $s2, $zero, no_valid_input

    # print Minimum:
    li   $v0,4
    la   $a0,min_msg
    syscall

    # print integer min (syscall 1)
    li   $v0,1
    move $a0, $s0
    syscall

    # print Maximum:
    li   $v0,4
    la   $a0,max_msg
    syscall

    li   $v0,1
    move $a0, $s1
    syscall

    # print Average message
    li   $v0,4
    la   $a0,avg_msg
    syscall

    # compute average of min and max as float: avg = (min + max) / 2.0
    addu $t3, $s0, $s1    # t3 = sum (min + max)   (use addu to avoid signed overflow trap)
    mtc1 $t3, $f0         # move int bits into FP reg f0
    cvt.s.w $f0, $f0      # convert integer (word) in f0 into single float in f0

    # load constant 2.0 into f2
    l.s  $f2, two
    div.s $f0, $f0, $f2   # f0 = f0 / 2.0

    # move result to $f12 for print_float syscall
    mov.s $f12, $f0
    li    $v0, 2
    syscall               # prints single float from $f12

    # newline after float
    li   $v0,4
    la   $a0,enter_msg    # reuse enter_msg as simple newline prompt (it contains text but at least moves to next line)
    syscall

    # exit program
    li   $v0,10
    syscall

no_valid_input:
    li   $v0,4
    la   $a0,no_input
    syscall

    li   $v0,10
    syscall
