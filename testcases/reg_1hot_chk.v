task run_test;
    reg [31:0] rdata;
    integer err_cnt;
    begin
        err_cnt = 0;

        $display("========================================================");
        $display("START TEST: reg_1hot_chk");
        $display("========================================================");

        //Ghi gia tri khac nhau va tat ca 8 thanh ghi
        write(ADDR_TCR, 32'h0000_0202, 4'hf); //div_val=2, div_en=1, timer_en=0
        write(ADDR_TDR0, 32'h1111_1111, 4'hf);
        write(ADDR_TDR1, 32'h2222_2222, 4'hf);
        write(ADDR_TCMP0, 32'h3333_3333, 4'hf);
        write(ADDR_TCMP1, 32'h4444_4444, 4'hf);
        write(ADDR_TIER, 32'h5555_5555, 4'hf); //bit[0] = 1
        write(ADDR_TISR, 32'h6666_6666, 4'hf); //RW1C -> 0
        write(ADDR_THCSR, 32'h7777_7777, 4'hf); //bit[0] = 1, dbg_mode=0 -> halt_ack=0

        //Sau khi ghi xong tat ca, doc lai va so sanh tung thanh ghi
        read(ADDR_TCR, rdata);
        if(rdata !== 32'h0000_0202) begin
            $display("[FAIL] TCR : exp = 32'h0000_0202, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TCR -> 32'h%08h",rdata);

        read(ADDR_TDR0, rdata);
        if(rdata !== 32'h1111_1111) begin
            $display("[FAIL] TDR0 : exp = 32'h1111_1111, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TDR0 -> 32'h%08h",rdata);

        read(ADDR_TDR1, rdata);
        if(rdata !== 32'h2222_2222) begin
            $display("[FAIL] TDR1 : exp = 32'h2222_2222, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TDR1 -> 32'h%08h",rdata);

        read(ADDR_TCMP0, rdata);
        if(rdata !== 32'h3333_3333) begin
            $display("[FAIL] TCMP0 : exp = 32'h3333_3333, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TCMP0 -> 32'h%08h",rdata);

        read(ADDR_TCMP1, rdata);
        if(rdata !== 32'h4444_4444) begin
            $display("[FAIL] TCMP1 : exp = 32'h4444_4444, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TCMP1 -> 32'h%08h",rdata);

        read(ADDR_TIER, rdata);
        if(rdata !== 32'h0000_0001) begin
            $display("[FAIL] TIER : exp = 32'h0000_0001, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TIER -> 32'h%08h",rdata);

        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TISR : exp = 32'h0000_0000, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TISR -> 32'h%08h",rdata);

        read(ADDR_THCSR, rdata);
        if(rdata !== 32'h0000_0001) begin
            $display("[FAIL] THCSR : exp = 32'h0000_0001, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] THCSR -> 32'h%08h",rdata);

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
