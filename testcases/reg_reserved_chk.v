task run_test;
    reg[31:0] rdata;
    reg[11:0] rsv_addr [0:4];
    integer i;
    integer err_cnt;
    begin
        err_cnt = 0;

        //Cac dia chi rsv can kiem tra
        rsv_addr[0] = 12'h020;
        rsv_addr[1] = 12'hFFC;
        rsv_addr[2] = 12'h024;
        rsv_addr[3] = 12'h500;
        rsv_addr[4] = 12'hFF8;

        $display("========================================================");
        $display("START TEST: reg_reserved_chk");
        $display("========================================================");

        //Ghi 0xFFFF_FFFF vao cac dia chi reserved va doc lai -> phai
        //luon bang 0
        for(i=0; i<5; i=i+1) begin
            write(rsv_addr[i], 32'hFFFF_FFFF, 4'hF);
            read(rsv_addr[i], rdata);
            if(rdata !== 32'h0) begin
                $display("[FAIL] Reserved addr 12'h%03h: exp = 32'h0, act = 32'h%08h", rsv_addr[i], rdata);
                err_cnt = err_cnt + 1;
            end
            else begin
                $display("[PASS] Reserved addr 12'h%03h -> 32'h%08h", rsv_addr[i], rdata);
            end
        end

        //Kiem tra them: ghi vao vung reserved khong lam anh huong cac
        //thanh ghi hop le
        read(ADDR_TCR, rdata);
        if(rdata !== 32'h0000_0100) begin
            $display("[FAIL] TCR bi anh huong: exp = 32'h0000_0100, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        read(ADDR_TDR0, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TDR0 bi anh huong: exp = 32'h0000_0000, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        read(ADDR_TCMP0, rdata);
        if(rdata !== 32'hFFFF_FFFF) begin
            $display("[FAIL] TCMP0 bi anh huong: exp = 32'hFFFF_FFFF, act = 32'h%08h",rdata);
            err_cnt = err_cnt + 1;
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
