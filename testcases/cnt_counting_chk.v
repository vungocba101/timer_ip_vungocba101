task run_test;
    reg[31:0] r0;
    reg[31:0] r1;
    reg[31:0] prev_r0;
    integer err_cnt;
    begin
        err_cnt = 0;

        //Counting behavior at boundary of TDR0 (with halt)
        reset;
        dbg_mode = 1;

        write(ADDR_TDR1, 32'h0, 4'hf);
        write(ADDR_TDR0, 32'hffff_ff00, 4'hf);
        write(ADDR_TCR, 32'h0000_0001, 4'hf); //timer_en=1, div_en=0

        repeat(256) @(posedge sys_clk);

        write(ADDR_THCSR, 32'h0000_0001, 4'hf); //halt_req=1
        read(ADDR_TDR0, r0);
        read(ADDR_TDR1, r1);

        if(r1 !== 32'h0000_0001 || r0 >= 32'h0000_0100) begin
            $display("[ERROR] failed: TDR1=0x%08h (exp 1), TDR0=0x%08h (exp < 0x100)",r1, r0);
            err_cnt=err_cnt+1;
        end

        write(ADDR_THCSR, 32'h0, 4'hf); //clear halt_req

        //ID 27,28,34: 64-bit overflow(with halt), then resume
        //& continue counting
        write(ADDR_TDR1, 32'hffff_ffff, 4'hf);
        write(ADDR_TDR0, 32'hffff_ff00, 4'hf);
        repeat(256) @(posedge sys_clk);

        write(ADDR_THCSR, 32'h1, 4'hf);
        read(ADDR_TDR0, r0);
        read(ADDR_TDR1, r1);
        if(r1 !== 32'h0 || r0 >= 32'h0000_0100) begin
            $display("[ERROR] failed: TDR1=0x%08h (exp 1), TDR0=0x%08h (exp < 0x100)",r1, r0);
            err_cnt=err_cnt+1;
        end

        write(ADDR_THCSR, 32'h0, 4'hf);
        dbg_mode = 0;
        prev_r0 = r0;
        repeat(50) @(posedge sys_clk);
        read(ADDR_TDR0, r0);
        if(r0 <= prev_r0) begin
            $display("[ERROR] ID34: stopped after overflow (%h -> %h)",prev_r0,r0);
            err_cnt=err_cnt+1;
        end

        //ID29
        write(ADDR_TDR1, 32'h0, 4'hf);
        write(ADDR_TDR0, 32'hffff_ff00, 4'hf);
        repeat(256) @(posedge sys_clk);
        read(ADDR_TDR0, r0);
        read(ADDR_TDR1, r1);
        if(r1 !== 32'h0000_0001 || r0 >= 32'h0000_0100) begin
            $display("[ERROR] failed: TDR1=0x%08h (exp 1), TDR0=0x%08h (exp < 0x100)",r1, r0);
            err_cnt=err_cnt+1;
        end

        //ID 30 & 31
        write(ADDR_TCR, 32'h0, 4'hf);
        read(ADDR_TDR0, r0);
        read(ADDR_TDR1, r1);
        if(r1 !== 32'h0 || r0 !== 32'h0) begin
            $display("[ERROR] failed: TDR1=0x%08h (exp 1), TDR0=0x%08h (exp < 0x100)",r1, r0);
            err_cnt=err_cnt+1;
        end

        write(ADDR_TDR0, 32'ha5a5_1234, 4'hf);
        write(ADDR_TDR1, 32'h5a5a_5678, 4'hf);
        read(ADDR_TDR0, r0);
        read(ADDR_TDR1, r1);
        if(r1 !== 32'h5a5a_5678 || r0 !== 32'ha5a5_1234) begin
            $display("[ERROR] failed: TDR1=0x%08h (exp 1), TDR0=0x%08h (exp < 0x100)",r1, r0);
            err_cnt=err_cnt+1;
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
