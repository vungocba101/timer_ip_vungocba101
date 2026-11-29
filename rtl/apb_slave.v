// =============================================================================
// 2. APB SLAVE INTERFACE: apb_slave
// =============================================================================
module apb_slave (
    input  wire sys_clk,
    input  wire sys_rst_n,
    input  wire tim_psel,
    input  wire tim_penable,
    input  wire tim_pwrite,
    output reg wr_en,
    output reg rd_en,
    output wire  tim_pready
);

    wire wr_en_pre, rd_en_pre;

    assign wr_en_pre      = tim_psel & tim_penable &  tim_pwrite & !tim_pready;
    assign rd_en_pre      = tim_psel & tim_penable & !tim_pwrite & !tim_pready;

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            wr_en <= 1'b0;
        else
            wr_en <= wr_en_pre;
    end

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            rd_en <= 1'b0;
        else
            rd_en <= rd_en_pre;
    end

    assign tim_pready = wr_en | rd_en;

endmodule
