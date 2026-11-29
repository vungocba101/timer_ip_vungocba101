task run_test;
    reg[31:0] rdata, r0_a, r0_b, r0_c;
    integer err_cnt;
    begin
        err_cnt = 0;

        //Halt & Resume in debug mode
        reset;
        dbg_mode = 1;
        write(ADDR_TCR, 32'h1, 4'hf);
        repeat(50) @(posedge sys_clk);

        write(ADDR_THCSR, 32'h1, 4'hf);
        read(ADDR_THCSR, rdata);
        if(rdata !== 32'h3) begin
            err_cnt = err_cnt +1;
        end

        read(ADDR_TDR0, r0_a);
        repeat(100) @(posedge sys_clk);
        read(ADDR_TDR0, r0_b);
        if(r0_b !== r0_a) begin
            err_cnt = err_cnt +1;
        end

        write(ADDR_THCSR, 32'h0, 4'hf);
        read(ADDR_THCSR, rdata);
        if(rdata !== 32'h0) begin
            err_cnt = err_cnt +1;
        end

        repeat(50) @(posedge sys_clk);
        read(ADDR_TDR0, r0_c);
        if(r0_c <= r0_b) begin
            err_cnt = err_cnt +1;
        end

        reset;
        dbg_mode = 1;
        write(ADDR_TCR, 32'h203, 4'hf);
        repeat(64) @(posedge sys_clk);

        write(ADDR_THCSR, 32'h1, 4'hf);
        read(ADDR_THCSR, rdata);
        if(rdata !== 32'h3) begin
            err_cnt = err_cnt +1;
        end

        read(ADDR_TDR0, r0_a);
        repeat(100) @(posedge sys_clk);
        read(ADDR_TDR0, r0_b);
        if(r0_b !== r0_a) begin
            err_cnt = err_cnt +1;
        end

        write(ADDR_THCSR, 32'h0, 4'hf);
        repeat(64) @(posedge sys_clk);
        read(ADDR_TDR0, r0_c);
        if(r0_c <= r0_b) begin
            err_cnt = err_cnt +1;
        end

        reset;
        dbg_mode = 0;
        write(ADDR_TCR, 32'h1, 4'hf);
        write(ADDR_THCSR, 32'h1, 4'hf);

        read(ADDR_THCSR, rdata);

        if(rdata !== 32'h1) begin
            err_cnt = err_cnt +1;
        end

        read(ADDR_TDR0, r0_a);
        repeat(50) @(posedge sys_clk);
        read(ADDR_TDR0, r0_b);
        if(r0_b <= r0_a) begin
            err_cnt = err_cnt +1;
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
