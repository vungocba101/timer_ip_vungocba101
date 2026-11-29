task run_test;
    reg[31:0] c1, c2, delta;
    reg[31:0] tcr_on, tcr_off;
    integer dv;
    integer period;
    integer exp_cnt;
    integer wait_cyc;
    integer err_cnt;
    begin
        err_cnt = 0;

        $display("========================================================");
        $display("START TEST: cnt_ctrl_chk");
        $display("========================================================");

        //default mode(div_en=0, div_val=1, timer_en=1)
        period = 1;
        exp_cnt = 16;
        wait_cyc = exp_cnt * period - 4;

        write(ADDR_TCR, 32'h0000_0101, 4'hf); //timer_en=1, div_en=0, div_val=1
        read(ADDR_TDR0, c1);
        repeat(wait_cyc) @(posedge sys_clk);
        read(ADDR_TDR0, c2);
        delta = c2-c1;
        if(delta !== exp_cnt) begin
            $display("[FAIL] Default mode (div_en=0): exp delta=%0d, act=%0d (c1=%0d, c2=%0d)",exp_cnt,delta,c1,c2);
            err_cnt = err_cnt+1;
        end else begin
            $display("[PASS] Default mode (div_en=0): delta=%0d in %0d cycles",delta,exp_cnt * period);
        end
        //Tat timer_en (1->0) giu nguyen div_en/div_val
        write(ADDR_TCR, 32'h0000_0100, 4'hf);

        //Control mode (div_en=1, div_val=0..8)
        //Doi div_val moi lan timer_en 1->0->1
        for(dv=0; dv<=8; dv=dv+1) begin
            period = (1 << dv);
            exp_cnt = (dv <= 4) ? 16 : 4;
            wait_cyc = exp_cnt * period - 4;

            tcr_on = {20'h0, dv[3:0], 6'h0, 1'b1, 1'b1}; //div_en=1, timer_en=1
            tcr_off = {20'h0, dv[3:0], 6'h0, 1'b1, 1'b0}; //div_en=1, timer_en=0

            write(ADDR_TCR, tcr_on, 4'hf);
            read(ADDR_TDR0, c1);
            repeat(wait_cyc) @(posedge sys_clk);
            read(ADDR_TDR0, c2);
            delta = c2-c1;

            if(delta !== exp_cnt) begin
                $display("[FAIL] Control mode (div_en=1, div_val=%0d, /%0d): exp delta=%0d, act=%0d (c1=%0d, c2=%0d)",dv,period,exp_cnt,delta,c1,c2);
                err_cnt = err_cnt+1;
            end else begin
                $display("[PASS] Control mode (div_en=1, div_val=%0d, /%0d): delta=%0d in %0d cycles",dv,period,delta,exp_cnt * period);
            end

            //Tat timer_en (1->0) truoc khi chuyen sang div_val
            //tiep theo
            write(ADDR_TCR, tcr_off, 4'hf);
        end

        //set div_val=2 nhung div_en=0 -> van dem theo sys_clk (/1)
        period = 1;
        exp_cnt = 16;
        wait_cyc = exp_cnt * period - 4;

        write(ADDR_TCR, 32'h0000_0201, 4'hf);// div_val=2, div_en=0, timer_en=1
        read(ADDR_TDR0, c1);
        repeat(wait_cyc) @(posedge sys_clk);
        read(ADDR_TDR0, c2);
        delta = c2-c1;
        if(delta !== exp_cnt) begin
            $display("[FAIL] (div_en=0, div_val=2): exp delta=%0d, act=%0d (c1=%0d, c2=%0d)",exp_cnt,delta,c1,c2);
            err_cnt = err_cnt+1;
        end else begin
            $display("[PASS] (div_en=0, div_val=2): delta=%0d in %0d cycles",delta,exp_cnt * period);
        end
        write(ADDR_TCR, 32'h0000_0200, 4'hf);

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
