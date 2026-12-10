* Ex 05 - 6T SRAM cell : write 1, hold, write 0, hold
* bit lines are driven by ideal write drivers in this testbench
.option post
.param supply=1.8
* generic 180 nm level-1 models (replace with the PDK .lib include in the lab)
.model nmos1 nmos level=1 vto=0.45  kp=170u lambda=0.05 gamma=0.4 phi=0.8
.model pmos1 pmos level=1 vto=-0.45 kp=60u  lambda=0.05 gamma=0.4 phi=0.8

vdd  vdd 0 'supply'
vwl  wl  0 pwl(0 0  2n 0  2.1n 1.8  8n 1.8  8.1n 0  22n 0  22.1n 1.8  28n 1.8  28.1n 0)
vbl  bl  0 pwl(0 1.8  20n 1.8  20.1n 0)
vblb blb 0 pwl(0 0    20n 0    20.1n 1.8)

* cross-coupled inverters (storage)
mp1 q  qb vdd vdd pmos1 w=1u   l=0.18u
mn1 q  qb 0   0   nmos1 w=2u   l=0.18u
mp2 qb q  vdd vdd pmos1 w=1u   l=0.18u
mn2 qb q  0   0   nmos1 w=2u   l=0.18u

* access transistors
mna bl  wl q  0 nmos1 w=1.5u l=0.18u
mnb blb wl qb 0 nmos1 w=1.5u l=0.18u

.ic v(q)=0 v(qb)=1.8
.tran 10p 40n uic
.probe v(wl) v(bl) v(blb) v(q) v(qb)
.end
