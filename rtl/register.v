// =============================================================================
// 3. REGISTER BLOCK: register
// =============================================================================
module register (
    input  wire        sys_clk,
    input  wire        sys_rst_n,
    input  wire        wr_en,
    input  wire        rd_en,
    input  wire        halt_ack,
    output wire        tim_pslverr,
    output wire        tdr_wr_en,
    output wire        tim_int,
    output wire [63:0] tdr_wr_data,
    input  wire [63:0] count,
    input  wire [3:0]  tim_pstrb,
    input  wire [11:0] tim_paddr,
    input  wire [31:0] tim_pwdata,
    output wire [31:0] tim_prdata,
    output reg         timer_en,
    output reg         div_en,
    output reg         halt_req,
    output reg  [3:0]  div_val
);

    reg int_st, int_en;

    // --- TCR (0x00): timer_en, div_en, div_val ---
    wire timer_wr_sel, timer_en_pre;
    assign timer_wr_sel = wr_en & (tim_paddr == 12'h00) & tim_pstrb[0] & !tim_pslverr;
    assign timer_en_pre = timer_wr_sel ? tim_pwdata[0] : timer_en;

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            timer_en <= 1'b0;
        else
            timer_en <= timer_en_pre;
    end

    wire div_en_wr_sel, div_en_pre;
    assign div_en_wr_sel = wr_en & (tim_paddr == 12'h00) & tim_pstrb[0] & !timer_en & !tim_pslverr;
    assign div_en_pre    = div_en_wr_sel ? tim_pwdata[1] : div_en;

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            div_en <= 1'b0;
        else
            div_en <= div_en_pre;
    end

    wire div_val_wr_sel;
    wire [3:0] div_val_pre;
    assign div_val_wr_sel = wr_en & (tim_paddr == 12'h00) & tim_pstrb[1] & !timer_en & !tim_pslverr;
    assign div_val_pre    = div_val_wr_sel ? tim_pwdata[11:8] : div_val;

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            div_val <= 4'b0001;
        else
            div_val <= div_val_pre;
    end

    // --- APB Error Response (tim_pslverr) ---
    wire err_div_en, err_div_val;
    assign err_div_en  = wr_en & (tim_paddr == 12'h00) & tim_pstrb[0] & timer_en & (tim_pwdata[1] != div_en);
    assign err_div_val = wr_en & (tim_paddr == 12'h00) & tim_pstrb[1] & ((tim_pwdata[11:8] > 4'd8) | (timer_en & (tim_pwdata[11:8] != div_val)));
    assign tim_pslverr = err_div_en | err_div_val;

    // --- TCMP0 (0x0C) & TCMP1 (0x10) ---
    reg  [31:0] tcmp0, tcmp1;
    wire        tcmp0_wr_sel, tcmp1_wr_sel;
    wire [31:0] tcmp0_pre, tcmp1_pre;

    assign tcmp0_wr_sel = wr_en & (tim_paddr == 12'h0C);
    assign tcmp1_wr_sel = wr_en & (tim_paddr == 12'h10);

    assign tcmp0_pre[7:0]   = (tcmp0_wr_sel & tim_pstrb[0]) ? tim_pwdata[7:0]   : tcmp0[7:0];
    assign tcmp0_pre[15:8]  = (tcmp0_wr_sel & tim_pstrb[1]) ? tim_pwdata[15:8]  : tcmp0[15:8];
    assign tcmp0_pre[23:16] = (tcmp0_wr_sel & tim_pstrb[2]) ? tim_pwdata[23:16] : tcmp0[23:16];
    assign tcmp0_pre[31:24] = (tcmp0_wr_sel & tim_pstrb[3]) ? tim_pwdata[31:24] : tcmp0[31:24];

    assign tcmp1_pre[7:0]   = (tcmp1_wr_sel & tim_pstrb[0]) ? tim_pwdata[7:0]   : tcmp1[7:0];
    assign tcmp1_pre[15:8]  = (tcmp1_wr_sel & tim_pstrb[1]) ? tim_pwdata[15:8]  : tcmp1[15:8];
    assign tcmp1_pre[23:16] = (tcmp1_wr_sel & tim_pstrb[2]) ? tim_pwdata[23:16] : tcmp1[23:16];
    assign tcmp1_pre[31:24] = (tcmp1_wr_sel & tim_pstrb[3]) ? tim_pwdata[31:24] : tcmp1[31:24];

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n) begin
            tcmp0 <= 32'hFFFF_FFFF;
            tcmp1 <= 32'hFFFF_FFFF;
        end else begin
            tcmp0 <= tcmp0_pre;
            tcmp1 <= tcmp1_pre;
        end
    end

    // --- TIER (0x14) & TISR (0x18) ---
    wire int_en_wr_sel, int_en_pre;
    assign int_en_wr_sel = wr_en & (tim_paddr == 12'h14) & tim_pstrb[0];
    assign int_en_pre    = int_en_wr_sel ? tim_pwdata[0] : int_en;

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            int_en <= 1'b0;
        else
            int_en <= int_en_pre;
    end

    wire int_st_clr, int_st_set, int_st_pre;
    assign int_st_clr = wr_en & (tim_paddr == 12'h18) & tim_pstrb[0] & tim_pwdata[0];
    assign int_st_set = (count == {tcmp1, tcmp0});
    assign int_st_pre = int_st_clr ? 1'b0 : (int_st_set ? 1'b1 : int_st);

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            int_st <= 1'b0;
        else
            int_st <= int_st_pre;
    end

    assign tim_int = int_st & int_en;

    // --- THCSR (0x1C): halt_req ---
    wire halt_req_wr_sel, halt_req_pre;
    assign halt_req_wr_sel = wr_en & (tim_paddr == 12'h1C) & tim_pstrb[0];
    assign halt_req_pre    = halt_req_wr_sel ? tim_pwdata[0] : halt_req;

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n)
            halt_req <= 1'b0;
        else
            halt_req <= halt_req_pre;
    end

    // --- TDR0 (0x04) & TDR1 (0x08) Write Data ---
    wire tdr0_wr_sel, tdr1_wr_sel;
    assign tdr0_wr_sel = wr_en & (tim_paddr == 12'h04);
    assign tdr1_wr_sel = wr_en & (tim_paddr == 12'h08);
    assign tdr_wr_en   = tdr0_wr_sel | tdr1_wr_sel;

    assign tdr_wr_data[7:0]   = (tdr0_wr_sel & tim_pstrb[0]) ? tim_pwdata[7:0]   : count[7:0];
    assign tdr_wr_data[15:8]  = (tdr0_wr_sel & tim_pstrb[1]) ? tim_pwdata[15:8]  : count[15:8];
    assign tdr_wr_data[23:16] = (tdr0_wr_sel & tim_pstrb[2]) ? tim_pwdata[23:16] : count[23:16];
    assign tdr_wr_data[31:24] = (tdr0_wr_sel & tim_pstrb[3]) ? tim_pwdata[31:24] : count[31:24];

    assign tdr_wr_data[39:32] = (tdr1_wr_sel & tim_pstrb[0]) ? tim_pwdata[7:0]   : count[39:32];
    assign tdr_wr_data[47:40] = (tdr1_wr_sel & tim_pstrb[1]) ? tim_pwdata[15:8]  : count[47:40];
    assign tdr_wr_data[55:48] = (tdr1_wr_sel & tim_pstrb[2]) ? tim_pwdata[23:16] : count[55:48];
    assign tdr_wr_data[63:56] = (tdr1_wr_sel & tim_pstrb[3]) ? tim_pwdata[31:24] : count[63:56];

    // --- Read Mux ---
    reg [31:0] tim_prdata_pre;

    always @(*) begin
        case (tim_paddr)
            12'h00:  tim_prdata_pre = {20'h0, div_val, 6'h0, div_en, timer_en};
            12'h04:  tim_prdata_pre = count[31:0];
            12'h08:  tim_prdata_pre = count[63:32];
            12'h0C:  tim_prdata_pre = tcmp0;
            12'h10:  tim_prdata_pre = tcmp1;
            12'h14:  tim_prdata_pre = {31'h0, int_en};
            12'h18:  tim_prdata_pre = {31'h0, int_st};
            12'h1C:  tim_prdata_pre = {30'h0, halt_ack, halt_req};
            default: tim_prdata_pre = 32'h0;
        endcase
    end

    assign tim_prdata = rd_en ? tim_prdata_pre : 32'h0;

endmodule
