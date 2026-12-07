interface mh_axi_aw_intf #(
  parameter int ADDR_WIDTH = 32,
  parameter int ID_WIDTH   = 4
) (
  input logic aclk
);
  // AW is the write-address channel: it carries burst metadata before write data arrives.
  logic aresetn;

  // awid identifies the write transaction; awaddr/awlen/awsize/awburst describe
  // its address burst, and awvalid/awready implement the address handshake.
  logic [ID_WIDTH-1:0]   awid;
  logic [ADDR_WIDTH-1:0] awaddr;
  logic [7:0]            awlen;
  logic [2:0]            awsize;
  logic [1:0]            awburst;
  logic                  awvalid;
  logic                  awready;

  aw_valid_hold: assert property (
    @(posedge aclk) disable iff (!aresetn)
    awvalid && !awready |=> awvalid
  ) else $error("AWVALID dropped before AWREADY");

  aw_payload_stable: assert property (
    @(posedge aclk) disable iff (!aresetn)
    awvalid && !awready |=> $stable({awid, awaddr, awlen, awsize, awburst})
  ) else $error("AW payload changed before the handshake");

endinterface
