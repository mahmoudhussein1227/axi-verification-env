interface mh_axi_b_intf #(
  parameter int ID_WIDTH = 4
) (
  input logic aclk
);
  // B is the write-response channel; bresp reports the result for bid's transaction.
  logic aresetn;

  logic [ID_WIDTH-1:0] bid;
  logic [1:0]          bresp;
  logic                bvalid;
  logic                bready;

  b_valid_hold: assert property (
    @(posedge aclk) disable iff (!aresetn)
    bvalid && !bready |=> bvalid
  ) else $error("BVALID dropped before BREADY");

  b_payload_stable: assert property (
    @(posedge aclk) disable iff (!aresetn)
    bvalid && !bready |=> $stable({bid, bresp})
  ) else $error("B payload changed before the handshake");

endinterface
