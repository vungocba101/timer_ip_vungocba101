task run_test;
    reg[31:0] rdata, wdata;
    reg[31:0] id53_vec[0:4];
    reg id53_err[0:4];
    reg [31:0] id53_exp [0:4];
    reg got_err;
    reg bad_timing;
    integer i;
    integer err_cnt;
    begin
        err_cnt = 0;

        reset;
        for(i=9; i<=15; i=i+1) begin
            wdata = (i << 8);
            bad_timing = 0;

            @(posedge sys_clk);
            tim_psel = 1;
            tim_penable = 0;
            tim_pwrite = 1;
            tim_paddr = ADDR_TCR;
            tim_pwdata = wdata;
            tim_pstrb = 4'hf;
            #1;
            if(tim_pslverr !== 0) bad_timing = 1;

            @(posedge sys_clk);
            tim_penable = 1;
            #1;
            if(tim_pready !== 0 || tim_pslverr !== 0) bad_timing = 1;

            @(posedge sys_clk);
            #1;
            if(tim_pready !== 1) bad_timing = 1;
            got_err = tim_pslverr;

            @(posedge sys_clk);
            tim_psel = 0;
            tim_penable = 0;
            tim_pwrite = 0;

            read(ADDR_TCR, rdata);
            if(got_err !== 1 || bad_timing !== 0 || rdata !== 32'h100)
                err_cnt = err_cnt+1;
        end

        bad_timing = 0;
        @(posedge sys_clk);
        tim_psel = 1;
        tim_penable = 0;
        tim_pwrite = 1;
        tim_paddr = ADDR_TCR;
        tim_pwdata = 32'h800;
        tim_pstrb = 4'hf;
        #1;
        if(tim_pslverr !== 0) bad_timing = 1;

        @(posedge sys_clk);
        tim_penable = 1;
        #1;
        if(tim_pready !== 0 || tim_pslverr !== 0) bad_timing = 1;

        @(posedge sys_clk);
        #1;
        if(tim_pready !== 1) bad_timing = 1;
        got_err = tim_pslverr;

        @(posedge sys_clk);
        tim_psel = 0;
        tim_penable = 0;
        tim_pwrite = 0;

        read(ADDR_TCR, rdata);
        if(got_err !== 0 || bad_timing !== 0 || rdata !== 32'h800)
            err_cnt = err_cnt+1;

        //Change div_en/div_val when timer_en is high
        reset;
        id53_vec[0] = 32'h1; id53_err[0] = 0; id53_exp[0] = 32'h1;
        id53_vec[1] = 32'h103; id53_err[1] = 1; id53_exp[1] = 32'h1;
        id53_vec[2] = 32'h100; id53_err[2] = 1; id53_exp[2] = 32'h1;
        id53_vec[3] = 32'h2; id53_err[3] = 1; id53_exp[3] = 32'h1;
        id53_vec[4] = 32'h0; id53_err[4] = 0; id53_exp[4] = 32'h0;

        for(i=0; i<5; i=i+1) begin
            bad_timing = 0;

            @(posedge sys_clk);
            tim_psel = 1;
            tim_penable = 0;
            tim_pwrite = 1;
            tim_paddr = ADDR_TCR;
            tim_pwdata = id53_vec[i];
            tim_pstrb = 4'hf;
            #1;
            if(tim_pslverr !== 0) bad_timing = 1;

            @(posedge sys_clk);
            tim_penable = 1;
            #1;
            if(tim_pready !== 0 || tim_pslverr !== 0) bad_timing = 1;

            @(posedge sys_clk);
            #1;
            if(tim_pready !== 1) bad_timing = 1;
            got_err = tim_pslverr;

            @(posedge sys_clk);
            tim_psel = 0;
            tim_penable = 0;
            tim_pwrite = 0;

            read(ADDR_TCR, rdata);
            if(got_err !== id53_err[i] || bad_timing !== 0 || rdata !== id53_exp[i])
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
