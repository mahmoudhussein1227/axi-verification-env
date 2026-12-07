interface mh_axi_w_intf #(
  parameter int DATA_WIDTH = 32
) (
  input logic aclk
);
  // W is the write-data channel; each beat carries data and byte-lane strobes.
  logic aresetn;

  // wdata contains the beat bytes, wstrb enables each byte lane,
  // wlast marks the final beat, and wvalid/wready implement the handshake.
  logic [DATA_WIDTH-1:0]   wdata;
  logic [DATA_WIDTH/8-1:0] wstrb;
  logic                    wlast;
  logic                    wvalid;
  logic                    wready;

  w_valid_hold: assert property (
    @(posedge aclk) disable iff (!aresetn)
    wvalid && !wready |=> wvalid
  ) else $error("WVALID dropped before WREADY");

  w_payload_stable: assert property (
    @(posedge aclk) disable iff (!aresetn)
    wvalid && !wready |=> $stable({wdata, wstrb, wlast})
  ) else $error("W payload changed before the handshake");

endinterface
