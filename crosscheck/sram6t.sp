* Ex 05 - 6T SRAM cell : write 1, hold, read 1, write 0, hold, read 0
.include models.inc
.model SW1 SW (vt=0.9 vh=0.1 ron=200 roff=1e12)
.param VDD=1.8 Wn=0.9u Wp=0.54u Wa=0.54u L=0.18u
Vdd vdd 0 DC {VDD}
* cell core : cross-coupled inverters (Q, QB) + access NMOS (WL)
Mp1 q  qb vdd vdd PMOS180 W={Wp} L={L}
Mn1 q  qb 0   0   NMOS180 W={Wn} L={L}
Mp2 qb q  vdd vdd PMOS180 W={Wp} L={L}
Mn2 qb q  0   0   NMOS180 W={Wn} L={L}
Mn3 bl  wl q  0 NMOS180 W={Wa} L={L}
Mn4 blb wl qb 0 NMOS180 W={Wa} L={L}
Cq  q  0 5f
Cqb qb 0 5f
Cbl  bl  0 100f
Cblb blb 0 100f
* phases of 10 ns : 0 write1 | 10 hold | 20 read1 | 30 write0 | 40 hold | 50 read0
Vwl  wl  0 PWL(0 {VDD} 9.9n {VDD} 10n 0 25n 0 25.1n {VDD} 29.9n {VDD} 30n 0 30.1n {VDD} 39.9n {VDD} 40n 0 55n 0 55.1n {VDD} 59.9n {VDD} 60n 0)
* precharge (active before each read)
Vpre pre 0 PWL(0 0 20n 0 20.1n {VDD} 24.9n {VDD} 25n 0 50n 0 50.1n {VDD} 54.9n {VDD} 55n 0)
Spb bl  vdd pre 0 SW1
Spbb blb vdd pre 0 SW1
* write drivers (enabled in write phases)
Vwe we 0 PWL(0 {VDD} 9.9n {VDD} 10n 0 30n 0 30.1n {VDD} 39.9n {VDD} 40n 0)
Vdata dat 0 PWL(0 {VDD} 30n {VDD} 30.1n 0 60n 0)
Vdatab datb 0 PWL(0 0 30n 0 30.1n {VDD} 60n {VDD})
Swb  bl  dat  we 0 SW1
Swbb blb datb we 0 SW1
.ic v(q)=0 v(qb)={VDD} v(bl)=0 v(blb)=0
.control
 set wr_singlescale
 tran 0.01n 60n uic
 wrdata tran.dat v(wl) v(bl) v(blb) v(q) v(qb)
 quit
.endc
.end
