# SPOILER: Bug answer key for axi_mem_slave.sv

Don't open this until your UVM environment has found what it can.

| # | Bug | Where | How to expose it |
|---|-----|-------|------------------|
| 1 | **FIXED in v8.** 16-beat WRAP **reads** don't wrap (behave like INCR). `ar_len_p1` is 4 bits, so ARLEN=15 gives 15+1 = 0 and the wrap mask becomes all ones. | Read path, `ar_len_p1` / `r_wmask` | WRAP read, ARLEN=15, start address not on the wrap boundary. Scoreboard data mismatch. Coverage cross: burst type x len. |
| 2 | **FIXED in v5.** WSTRB bit 3 is ignored: byte lane 3 is always written. | Memory write, `(i == 3)` | Write with `wstrb[3]=0` and nonzero data, then read back. Needs random strobes, not only 4'hF. |
| 3 | **FIXED in v4.** Read DECERR returns SLVERR (2'b10) instead of DECERR (2'b11). Writes return the correct DECERR. | `rresp` assign | Read from an address >= 4 KB. Check RRESP in the scoreboard or an assertion. |
| 4 | **FIXED in v2.** BID was driven from the live `awid` input, not the latched ID. | `bid` assign | Back-to-back writes with different IDs. The master presents the next AW while B is pending, so BID changes. Sequences need zero-gap traffic. |
| 5 | **FIXED in v6.** RLAST is never asserted on single-beat bursts (ARLEN=0). | `rlast` assign | Read with ARLEN=0. Protocol checker or monitor sees RLAST missing. |
| 6 | **FIXED in v7.** After 15 consecutive cycles of RREADY low, the slave advances to the next beat and drops data. | Read FSM, `r_stall` | Long RREADY backpressure (>=16 cycles) during a multi-beat read. Needs a driver with a configurable ready-delay distribution. Assertion: RDATA/RID/RLAST stable while RVALID && !RREADY. |
| 7 | **FIXED in v3.** The range check looks only at the start address, so a burst that starts in range and runs past 4 KB is not flagged DECERR. Out-of-range writes are silently dropped and reads return 0 with OKAY. | `w_err` / `r_err` calculation | Needs a burst that starts in range and runs past the end of memory. With the default 4 KB memory that would cross a 4 KB boundary, which AXI forbids, so instantiate with a non-multiple depth, e.g. `MEM_DEPTH=1000` (4000 bytes), and send an INCR burst such as start 0xF90, len=7. Constrain some random addresses near the end of memory. |

## Notes for your environment

- Your reference model should implement the spec at the top of the RTL, not mirror the RTL.
- Useful SVA checks: VALID stability, payload stability, RLAST position, BID/RID vs AWID/ARID, response code on out-of-range addresses.
- Coverage ideas: burst type x len x size, strobe patterns, address near the end of memory, backpressure length bins, ID reuse back-to-back, write/read to the same address.
