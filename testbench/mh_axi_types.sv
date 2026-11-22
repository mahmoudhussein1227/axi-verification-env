`ifndef MH_AXI_TYPES_FILE_SV
    `define MH_AXI_TYPES_FILE_SV

    // AXI burst encodings used by address transactions and the DUT interfaces.
    // RESERVED is retained so tests and the model can identify unsupported bursts.
    typedef enum logic [1:0] {
        FIXED = 2'b00,
        INCR  = 2'b01,
        WRAP  = 2'b10,
        RESERVED = 2'b11
    } mh_axi_burst_type_e;

    // Response encodings shared by the read/write monitors, model, and scoreboard.
    typedef enum logic[1:0] { AXI_OK = 2'b00 , AXI_ERR = 2'b11 } response_e;
`endif