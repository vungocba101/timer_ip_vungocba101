// =============================================================================
// 4. COUNTER CONTROL: counter_control
// =============================================================================
module counter_control (
    input  wire       sys_clk,
    input  wire       sys_rst_n,
    input  wire       timer_en,
    input  wire       div_en,
    input  wire       halt_req,
    input  wire       dbg_mode,
    input  wire [3:0] div_val,
    output wire       cnt_en,
    output reg        halt_ack
);

    wire halt_ack_pre;
    assign halt_ack_pre = halt_req & dbg_mode;

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            halt_ack <= 1'b0;
        else
            halt_ack <= halt_ack_pre;
    end

    wire counter_control_mode;
    assign counter_control_mode = timer_en & div_en;

    reg [7:0] int_cnt, cnt_limits;

    always @(*) begin
        case (div_val)
            4'b0001: cnt_limits = 8'd1;
            4'b0010: cnt_limits = 8'd3;
            4'b0011: cnt_limits = 8'd7;
            4'b0100: cnt_limits = 8'd15;
            4'b0101: cnt_limits = 8'd31;
            4'b0110: cnt_limits = 8'd63;
            4'b0111: cnt_limits = 8'd127;
            4'b1000: cnt_limits = 8'd255;
            default: cnt_limits = 8'd0;
        endcase
    end

    wire is_cnt_limit;
    assign is_cnt_limit = (int_cnt == cnt_limits);

    wire int_cnt_clr;
    assign int_cnt_clr = is_cnt_limit | !timer_en | !div_en;

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            int_cnt <= 8'd0;
        else if (halt_ack_pre)
            int_cnt <= int_cnt;
        else if (int_cnt_clr)
            int_cnt <= 8'd0;
        else
            int_cnt <= int_cnt + 1'b1;
    end

    wire default_mode_cnt_en, control_mode_cnt_en;
    assign default_mode_cnt_en = timer_en & !div_en;
    assign control_mode_cnt_en = counter_control_mode & ((div_val == 4'd0) | is_cnt_limit);

    assign cnt_en = !halt_ack_pre & (default_mode_cnt_en | control_mode_cnt_en);

endmodule
