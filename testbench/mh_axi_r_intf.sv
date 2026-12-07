interface mh_axi_r_intf #(
  parameter int DATA_WIDTH = 32,
  parameter int ID_WIDTH   = 4
) (
  input logic aclk
);
  // R is the read-data channel: one beat is transferred on each ready/valid handshake.
  logic aresetn;

  // rid identifies the transaction, rresp reports the beat's response status,
  // rlast marks the final beat, and rready permits back-pressure from the receiver.
  logic [ID_WIDTH-1:0]   rid;
  logic [DATA_WIDTH-1:0] rdata;
  logic [1:0]            rresp;
  logic                  rlast;
  logic                  rvalid;
  logic                  rready;

  r_valid_hold: assert property (
    @(posedge aclk) disable iff (!aresetn)
    rvalid && !rready |=> rvalid
  ) else $error("RVALID dropped before RREADY");

  r_payload_stable: assert property (
    @(posedge aclk) disable iff (!aresetn)
    rvalid && !rready |=> $stable({rid, rdata, rresp, rlast})
  ) else $error("R payload changed before the handshake");

endinterface
