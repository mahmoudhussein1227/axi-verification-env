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

endinterface
