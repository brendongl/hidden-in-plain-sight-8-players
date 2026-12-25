; TEST ONLY: GamePad.GetState(5..8) returns pads 1..4
@be044 be048
and w1,w19,#3
; TEST ONLY: "any player" press checks start at pad 1 or pad 5, switching every 0.87 s, so mirrored pads can join
@316b98 316be8  replaces the release block
and x20,x20,#0xffffffff
mrs x22,cntpct_el0
lsr x22,x22,#24
and x22,x22,#1
lsl x22,x22,#2
mov x23,#8
l: mov x0,x19
mov x1,x20
and x2,x22,#7
orr x2,x2,#0x100000000
mov x3,x21
bl 0x316b50
tbnz w0,#0,0x316be8
add x22,x22,#1
sub x23,x23,#1
cbnz x23,l
mov w0,wzr
b 0x316bec
