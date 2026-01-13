module DMAC_tb;

    // --- 1. PARAMETERS ---
    localparam CTRL_WIDTH = 8;
    localparam DATA_WIDTH = 8;
    localparam ADDR_WIDTH = 8;
    localparam HALF_PERIOD = 10; // 10ns = 50MHz Clock

    // --- 2. SIGNALS (REG & WIRE) ---
    // INPUTS cho DMAC (từ Testbench)
    reg Clock = 1'b0;
    reg nReset;
    reg dreq;
    reg Hlda;
    reg cs_n, iorin_n, iowin_n;
    reg [3:0] ain;
    
    // OUTPUTS từ DMAC
    wire Hreq, Dack;
    wire MemW_n, MemR_n;
    wire [ADDR_WIDTH-1:0] addr_R, addr_W;
    wire [DATA_WIDTH-1:0] data_out;
    
    // INOUT (Tristate Bus) 
    inout wire [DATA_WIDTH-1:0] dbin; 
    reg [DATA_WIDTH-1:0] dbin_driver;
    reg dbin_en; // Tín hiệu điều khiển driver của Testbench (TB)
    
    // Trình điều khiển cho Bus (khi CPU/TB ghi) 
    // TB chỉ lái bus dbin khi dbin_en = 1'b1
    assign dbin = (dbin_en == 1'b1) ? dbin_driver : {DATA_WIDTH{1'bZ}}; 
    
    // Memory Data (Giả lập Dữ liệu đọc từ Memory)
    reg [DATA_WIDTH-1:0] data_in_mem;

    // --- 3. CLOCK GENERATOR ---
    always #HALF_PERIOD Clock = ~Clock;

    // --- 4. DMAC INSTANTIATION ---
    DMAC #(
        .CTRL_WIDTH(CTRL_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .Clock(Clock), .nReset(nReset), .dreq(dreq), .Hlda(Hlda),
        .Hreq(Hreq), .Dack(Dack),
        
        .cs_n(cs_n), .iorin_n(iorin_n), .iowin_n(iowin_n), .ain(ain),
        .dbin(dbin),
        
        .MemW_n(MemW_n), .MemR_n(MemR_n), 
        .data_in(data_in_mem), 
        .addr_R(addr_R), .addr_W(addr_W),
        .data_out(data_out)
    );

    // --- 5. INITIAL BLOCK (Mô phỏng) ---
    initial begin
        // Khởi tạo Dump file cho GTKWave
        $dumpfile("DMAC.vcd");
        $dumpvars(0, DMAC_tb);
        
        // 5.1. RESET
        $display("T=%0t: Start Reset...", $time);
        nReset = 1'b0; // Active low reset
        dreq = 1'b0;
        Hlda = 1'b0;
        cs_n = 1'b1;
        dbin_en = 1'b0; // Đảm bảo TB không lái bus trong Reset
        
        #20; // 2 chu kỳ clock
        nReset = 1'b1; // Hết reset

        // 5.2. CẤU HÌNH THANH GHI (CPU Write)
        $display("T=%0t: CPU writes registers...", $time);
        cs_n = 1'b0; iowin_n = 1'b0; iorin_n = 1'b1; // Kích hoạt Write
        dbin_en = 1'b1; // Bật driver của Testbench
        
        // Ghi SAR0 (Source Address Register - Địa chỉ 0001) = 0x10
        ain = 4'h1;
        dbin_driver = 8'h10;
        #20;

        // Ghi DAR (Destination Address Register - Địa chỉ 0011) = 0x30
        ain = 4'h3;
        dbin_driver = 8'h30;
        #20;
        
        // Ghi RIR (Row/Length Register - Địa chỉ 0100) = 0x05 (Di chuyển 5 từ)
        ain = 4'h4;
        dbin_driver = 8'h05;
        #20;
        
        cs_n = 1'b1; iowin_n = 1'b1; // Kết thúc Write
        dbin_en = 1'b0; // Tắt driver của Testbench (bus thả nổi)

        // 5.3. BẮT ĐẦU CHU KỲ DMA (Interface)
        $display("T=%0t: Device requests DMA (dreq=1)", $time);
        dreq = 1'b1;
        
        // Chờ Hreq active và mô phỏng Hlda
        @(posedge Hreq);
        $display("T=%0t: Hreq received. Hlda=1 (CPU gives up bus)", $time);
        #20 Hlda = 1'b1; // CPU nhả bus

        // Chờ Dack active (DMAC đã chiếm bus và bắt đầu Data transfer)
        @(posedge Dack);
        Hlda = 1'b0; // Nhả Hlda
        $display("T=%0t: Dack received. Data transfer starts.", $time);

        // 5.4. MÔ PHỎNG DATA TRANSFER (5 chu kỳ Read/Write)
        
        // Loop mô phỏng 5 lần đọc/ghi
        repeat (5) begin
            // Chu kỳ 1: READ (MemR_n='0')
            @(negedge MemR_n);
            data_in_mem = {$random} % 256; // Giả lập dữ liệu đọc ngẫu nhiên (0-255)
            $display("T=%0t: MEM_READ (Addr_R=%h, Data_in=%h)", $time, addr_R, data_in_mem);
            #20; // Đọc xong

            // Chu kỳ 2: WRITE (MemW_n='0')
            @(negedge MemW_n);
            $display("T=%0t: MEM_WRITE (Addr_W=%h, Data_out=%h)", $time, addr_W, data_out);
            #20; // Ghi xong
        end

        // Chờ Done signal
        #200;
        $display("T=%0t: Simulation finished.", $time);
        $finish;
    end
endmodule