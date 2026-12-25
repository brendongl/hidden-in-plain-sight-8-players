; TEST ONLY: each physical pad is two players, so four virtual pads give eight independent players.
;   players 1-4: left stick + face buttons, L/R, Plus          (pad 1-4)
;   players 5-8: right stick, D-pad = face buttons, ZL/ZR = L/R, Minus = Plus   (same pads)
@be040 be058  GamePad.GetState: call the platform, then rewrite the state
b 0x301f90
@301f90 302160  dead space left by the join-screen layout loop
mov x8,x20
and w1,w19,#3
mov w2,#1
blr x3
ldr w9,[x20,#8]              ; Buttons
cmp w19,#4
b.ge up
and w9,w9,#0xfffffff0        ; players 1-4 lose D-pad, Back, triggers, right stick
and w9,w9,#0xffffffdf
and w9,w9,#0xff3fffff
str w9,[x20,#8]
stur xzr,[x20,#0x24]
b out
up: and w10,w9,#0xf          ; D-pad -> A/B/X/Y
lsl w10,w10,#12
lsr w11,w9,#1                ; Back -> Start
and w11,w11,#0x10
orr w10,w10,w11
lsr w11,w9,#15               ; left trigger -> left shoulder
and w11,w11,#0x100
orr w10,w10,w11
lsr w11,w9,#13               ; right trigger -> right shoulder
and w11,w11,#0x200
orr w10,w10,w11
str w10,[x20,#8]
ldur x11,[x20,#0x24]          ; right stick becomes the left stick
stur x11,[x20,#0x1c]
out: stur xzr,[x20,#0xc]  ; D-pad state released
stur xzr,[x20,#0x14]
ldp x20,x19,[sp,#0x10]
ldp x29,x30,[sp],#0x20
ret
