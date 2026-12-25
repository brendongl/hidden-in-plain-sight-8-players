; Hidden in Plain Sight (Switch) v1.0.1 / update v65536 : 4 -> 8 local players. "@start end" in the loaded main image.
; ---- console + engine ----
@bde80 bde88  FNA GamePad.DetermineNumGamepads: 8
mov w0,#8
ret
@1d9f218 1d9f21c  drop the second SetSupportedNpadIdType (handheld + No1-4); the first call lists No1-8
nop
@1d9f224 1d9f228  controller applet at boot: 2-8 players
mov w8,#0x802
; ---- InputState ----
@315c10 315c14
mov w21,#8
@315c78 315c7c
mov w24,#8
@315ccc 315cd0
mov w8,#8
@31613c 316140
cmp x20,#8
@3169e8 316a38  IsNewKeyPress, any player
and x20,x20,#0xffffffff
mov x23,#0x100000000
l: mov x0,x19
mov x1,x20
mov x2,x23
mov x3,x22
bl 0x3169a0
tbnz w0,#0,0x316a38
add x23,x23,#1
tbz x23,#3,l
mov w0,wzr
b 0x316a3c
@316b98 316be8  IsNewButtonPress, any player
and x20,x20,#0xffffffff
mov x23,#0x100000000
l: mov x0,x19
mov x1,x20
mov x2,x23
mov x3,x21
bl 0x316b50
tbnz w0,#0,0x316be8
add x23,x23,#1
tbz x23,#3,l
mov w0,wzr
b 0x316bec
@316d54 316da8  IsButtonDown, any player (calls IsNewButtonPress like the original)
and x21,x21,#0xffffffff
mov x22,#0x100000000
l: mov x0,x20
mov x1,x21
mov x2,x22
mov x3,x19
bl 0x316b50
tbnz w0,#0,0x316da8
add x22,x22,#1
tbz x22,#3,l
ldp x20,x19,[sp,#0x20]
mov w0,wzr
b 0x316db0
@316e68 316eb8  IsKeyDown, any player
and x19,x19,#0xffffffff
mov x22,#0x100000000
l: mov x0,x20
mov x1,x19
mov x2,x22
mov x3,x21
bl 0x316e20
tbnz w0,#0,0x316eb8
add x22,x22,#1
tbz x22,#3,l
ldp x20,x19,[sp,#0x30]
mov w0,wzr
b 0x316ec0
; ---- Player constructor: eight different colours (packed ABGR) ----
@3327ac 332880
mov w8,#0x00ff
movk w8,#0xff00,lsl #16      ; Red
mov w9,#0xff00
movk w9,#0xff00,lsl #16      ; Lime
cmp w20,#1
csel w8,w9,w8,eq
mov w9,#0x6941
movk w9,#0xffe1,lsl #16      ; RoyalBlue
cmp w20,#2
csel w8,w9,w8,eq
mov w9,#0xffff
movk w9,#0xff00,lsl #16      ; Yellow
cmp w20,#3
csel w8,w9,w8,eq
mov w9,#0x8cff
movk w9,#0xff00,lsl #16      ; DarkOrange
cmp w20,#4
csel w8,w9,w8,eq
mov w9,#0x14ff
movk w9,#0xff93,lsl #16      ; DeepPink
cmp w20,#5
csel w8,w9,w8,eq
mov w9,#0xff00
movk w9,#0xffff,lsl #16      ; Aqua
cmp w20,#6
csel w8,w9,w8,eq
mov w9,#0xd3d3
movk w9,#0xffd3,lsl #16      ; LightGray
cmp w20,#7
csel w8,w9,w8,eq
str w8,[x19,#0x38]
b 0x332880
; ---- controller selection: two rows of four, names "P1".."P8" ----
@300bb0 300bb4
mov w21,#8
@3029ec 3029f0
cmp w8,#7
@303e54 303e58
cmp w8,#8
@301f28 302160  slot and label positions; w8 = button height
asr w8,w8,#1
ldr x9,[x19,#0xe8]
ldr x9,[x9,#0x10]
ldr x10,[x19,#0xf0]
ldr x10,[x10,#0x10]
mov w11,wzr
l: and w12,w11,#3
add w12,w12,#1
lsl w12,w12,#8
scvtf s0,w12                 ; 256, 512, 768, 1024
lsr w13,w11,#2
mov w14,#200
madd w13,w13,w14,w14         ; row 200 / 400
sub w12,w13,w8
scvtf s1,w12
stp s0,s1,[x9],#8
add w12,w13,w8
add w12,w12,#15
scvtf s1,w12
stp s0,s1,[x10],#8
add w11,w11,#1
cmp w11,#8
b.lt l
b 0x302160
@303e6c 303ec4  "P" + (index + 1); this is the name every other screen shows
adrp x8,0x393e000
ldr x20,[x8,#0x338]           ; string constant "P"
mov x27,x0
ldr w8,[x25]
add w8,w8,#1
str w8,[sp,#0x50]
add x0,sp,#0x50
bl 0x44a820
b 0x303ec4
; ---- shared per-player text positions; unchanged when only players 1-4 are in ----
@30b930 30b934
mov w8,#8
@30b964 30ba44
str x0,[x19,#0xc0]
ldr x8,[x0,#0x10]
ldr x9,[x19,#0x70]           ; List<Player>
ldr w10,[x9,#0x18]
ldr x9,[x9,#0x10]
ldr x9,[x9,#0x10]
mov w11,wzr                  ; highest player index
m: cbz w10,d
sub w10,w10,#1
ldr x12,[x9,w10,uxtw #3]
ldr w12,[x12,#0x10]
cmp w12,w11
csel w11,w12,w11,gt
b m
d: mov w12,#256
mov w13,#256
mov w14,#160
mov w15,wzr
cmp w11,#4
b.lt go
mov w12,#100                 ; eight columns, every other one 90 px lower
mov w13,#140
mov w14,#70
mov w15,#90
go: mov w9,wzr
l: madd w10,w9,w13,w12
scvtf s0,w10
and w10,w9,#1
madd w10,w10,w15,w14
scvtf s1,w10
stp s0,s1,[x8],#8
add w9,w9,#1
cmp w9,#8
b.lt l
b 0x30ba44
; ---- results lists: start 20 px above centre, 37 px per line, so eight fit above the buttons ----
@307eb4 307eb8
mov w21,#-20
@308070 308074
add w21,w21,#37
@32a044 32a048
mov w21,#-20
@32a1f8 32a1fc
add w21,w21,#37
@326f24 326f28
mov w21,#-20
@3270e8 3270ec
add w21,w21,#37
@322524 322528
mov w21,#-20
@3226d8 3226dc
add w21,w21,#37
; ---- Death Race: reticle start, second column for players 5-8 ----
@307130 307238
ldr w8,[x28,#0x10]
and w9,w8,#3
add w9,w9,#1
mov w10,#144
mul w9,w9,w10
scvtf s1,w9
lsr w8,w8,#2
mov w10,#160
mov w11,#800
msub w8,w8,w10,w11
scvtf s0,w8
ldr x21,[x28,#0x28]
ldr x22,[x19,#0x80]
sub x0,x29,#0x38
bl 0xe8090
ldp s0,s1,[x0]
mov x0,x22
bl 0x2f9ae0
mov x0,x21
bl 0x2fe4d0
b 0x307018
; ---- main menu: stop rumble on all eight ----
@31de0c 31de50
fmov s8,wzr
mov w20,wzr
l: mov v0.16b,v8.16b
mov v1.16b,v8.16b
mov w0,w20
bl 0xbe0f0
add w20,w20,#1
cmp w20,#8
b.ne l
; ---- Assassin results: "P" + (index + 1) instead of "Player " + PlayerIndex name (only four names exist) ----
@2f5ba0 2f5bdc
adrp x21,0x393e000
ldr x21,[x21,#0x338]
ldr w8,[x22]
add w8,w8,#1
str w8,[sp]
mov x0,sp
bl 0x44a820
b 0x2f5bdc
