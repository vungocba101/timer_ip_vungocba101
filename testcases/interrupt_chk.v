task run_test;
    reg[31:0] rdata, r0, prev_r0;
    integer err_cnt;
    begin
        err_cnt = 0;

        //ID60 & 61
        reset;
        write(ADDR_TCMP1, 32'h0, 4'hf);
        write(ADDR_TCMP0, 32'hff, 4'hf);
        write(ADDR_TCR, 32'h1, 4'hf);//timer_en=1
        repeat(256) @(posedge sys_clk);

        read(ADDR_TISR, rdata);
        if(rdata !== 32'h1 || tim_int !== 0) begin
            err_cnt = err_cnt+1;
        end

        write(ADDR_TISR, 32'h0, 4'hf); //write 0 -> remains 1
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h1 || tim_int !== 0) begin
            err_cnt = err_cnt+1;
        end

        write(ADDR_TISR, 32'h1, 4'hf); //write 1 -> cleared to 0
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0 || tim_int !== 0) begin
            err_cnt = err_cnt+1;
        end

        //ID62
        reset;
        write(ADDR_TDR0, 32'hffff_ffff, 4'hf);
        write(ADDR_TDR1, 32'hffff_ffff, 4'hf);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h1 || tim_int !== 0) begin
            err_cnt = err_cnt+1;
        end

        //ID 63, 33, 64
        reset;
        write(ADDR_TCMP1, 32'h0, 4'hf);
        write(ADDR_TCMP0, 32'hff, 4'hf);
        write(ADDR_TIER, 32'h1, 4'hf);//int_en=1
        write(ADDR_TCR, 32'h1, 4'hf);//timer_en=1
        repeat(256) @(posedge sys_clk);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h1 || tim_int !== 1) begin
            err_cnt = err_cnt+1;
        end

        //ID 33
        read(ADDR_TDR0, prev_r0);
        repeat(50) @(posedge sys_clk);
        read(ADDR_TDR0, r0);
        if(r0 <= prev_r0) begin
            err_cnt = err_cnt+1;
        end

        //ID 64
        write(ADDR_TISR, 32'h0, 4'hf);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h1 || tim_int !== 1) begin
            err_cnt = err_cnt+1;
        end

        write(ADDR_TISR, 32'h1, 4'hf);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0 || tim_int !== 0) begin
            err_cnt = err_cnt+1;
        end

        //ID 65
        reset;
        write(ADDR_TDR0, 32'hffff_ffff, 4'hf);
        write(ADDR_TDR1, 32'hffff_ffff, 4'hf);
        write(ADDR_TIER, 32'h1, 4'hf);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h1 || tim_int !== 1) begin
            err_cnt = err_cnt+1;
        end

        //ID 67 & 66
        write(ADDR_TCMP1, 32'h0, 4'hf);
        write(ADDR_TCMP0, 32'hff, 4'hf);
        write(ADDR_TIER, 32'h1, 4'hf);
        write(ADDR_TCR, 32'h1, 4'hf);
        repeat(256) @(posedge sys_clk);

        write(ADDR_TCR, 32'h0, 4'hf);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h1 || tim_int !== 1) begin
            err_cnt = err_cnt+1;
        end

        write(ADDR_TIER, 32'h0, 4'hf);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h1 || tim_int !== 0) begin
            err_cnt = err_cnt+1;
        end

        //ID 59
        write(ADDR_TIER, 32'h1, 4'hf);
        reset;
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0 || tim_int !== 0) begin
            err_cnt = err_cnt+1;
        end

        write(ADDR_TCMP1, 32'h0, 4'hf);
        write(ADDR_TCMP0, 32'hff, 4'hf);
        write(ADDR_TIER, 32'h1, 4'hf);
        write(ADDR_TCR, 32'h1, 4'hf);
        repeat(256) @(posedge sys_clk);

        read(ADDR_TISR, rdata);
        if(rdata !== 32'h1 || tim_int !== 1) begin
            err_cnt = err_cnt+1;
        end

        $display("========================================================");
        if(err_cnt == 0)
            $display("Test_result PASSED");
        else begin
            $display("Total errors = %0d",err_cnt);
            $display("Test_result FAILED");
        end
        $display("========================================================");
    end
endtask
