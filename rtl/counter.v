// =============================================================================
// 5. 64-BIT COUNTER: counter
// =============================================================================
module counter (
    input  wire        sys_clk,
    input  wire        sys_rst_n,
    input  wire        timer_en,
    input  wire        cnt_en,
    input  wire        tdr_wr_en,
    input  wire [63:0] tdr_wr_data,
    output reg  [63:0] count
);

    reg timer_en_d;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            timer_en_d <= 1'b0;
        else
            timer_en_d <= timer_en;
    end

    wire timer_en_fall;
    assign timer_en_fall = timer_en_d & !timer_en;

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            count <= 64'd0;
        else if (timer_en_fall)
            count <= 64'd0;
        else if (tdr_wr_en)
            count <= tdr_wr_data;
        else if (cnt_en)
            count <= count + 64'd1;
    end

endmodule
