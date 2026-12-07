interface mh_axi_ar_intf #(
  parameter int ADDR_WIDTH = 32,
  parameter int ID_WIDTH   = 4
) (
  input logic aclk
);
  // AR is the read-address channel: it carries burst metadata from master to slave.
  logic aresetn;

  // arid identifies the read transaction; araddr/arlen/arsize/arburst describe
  // the first beat and the burst shape, with arvalid/arready implementing the handshake.
  logic [ID_WIDTH-1:0]   arid;
  logic [ADDR_WIDTH-1:0] araddr;
  logic [7:0]            arlen;
  logic [2:0]            arsize;
  logic [1:0]            arburst;
  logic                  arvalid;
  logic                  arready;

  ar_valid_hold: assert property (
    @(posedge aclk) disable iff (!aresetn)
    arvalid && !arready |=> arvalid
  ) else $error("ARVALID dropped before ARREADY");

  ar_payload_stable: assert property (
    @(posedge aclk) disable iff (!aresetn)
    arvalid && !arready |=> $stable({arid, araddr, arlen, arsize, arburst})
  ) else $error("AR payload changed before the handshake");

endinterface
