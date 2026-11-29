// =============================================================================
// 1. TOP MODULE: timer_top
// =============================================================================
module timer_top (
    input  wire        sys_clk,
    input  wire        sys_rst_n,
    input  wire        tim_psel,
    input  wire        tim_pwrite,
    input  wire        tim_penable,
    input  wire [11:0] tim_paddr,
    input  wire [31:0] tim_pwdata,
    input  wire [3:0]  tim_pstrb,
    input  wire        dbg_mode,
    output wire [31:0] tim_prdata,
    output wire        tim_pready,
    output wire        tim_pslverr,
    output wire        tim_int
);

    wire        wr_en, rd_en;
    wire        cnt_en;
    wire        timer_en;
    wire        div_en;
    wire [3:0]  div_val;
    wire        halt_req;
    wire        halt_ack;
    wire [63:0] count;
    wire [63:0] tdr_wr_data;
    wire        tdr_wr_en;

    apb_slave apb_slave_inst (
        .sys_clk    (sys_clk),
        .sys_rst_n  (sys_rst_n),
        .tim_psel   (tim_psel),
        .tim_penable(tim_penable),
        .tim_pwrite (tim_pwrite),
        .wr_en      (wr_en),
        .rd_en      (rd_en),
        .tim_pready (tim_pready)
    );

    register register_inst (
        .sys_clk    (sys_clk),
        .sys_rst_n  (sys_rst_n),
        .wr_en      (wr_en),
        .rd_en      (rd_en),
        .halt_ack   (halt_ack),
        .count      (count),
        .tim_pstrb  (tim_pstrb),
        .tim_paddr  (tim_paddr),
        .tim_pwdata (tim_pwdata),
        .tim_prdata (tim_prdata),
        .tim_pslverr(tim_pslverr),
        .tim_int    (tim_int),
        .tdr_wr_en  (tdr_wr_en),
        .tdr_wr_data(tdr_wr_data),
        .timer_en   (timer_en),
        .div_en     (div_en),
        .halt_req   (halt_req),
        .div_val    (div_val)
    );

    counter_control counter_control_inst (
        .sys_clk  (sys_clk),
        .sys_rst_n(sys_rst_n),
        .timer_en (timer_en),
        .div_en   (div_en),
        .halt_req (halt_req),
        .dbg_mode (dbg_mode),
        .div_val  (div_val),
        .cnt_en   (cnt_en),
        .halt_ack (halt_ack)
    );

    counter counter_inst (
        .sys_clk    (sys_clk),
        .sys_rst_n  (sys_rst_n),
        .timer_en   (timer_en),
        .cnt_en     (cnt_en),
        .tdr_wr_en  (tdr_wr_en),
        .tdr_wr_data(tdr_wr_data),
        .count      (count)
    );

endmodule
