# DMAC_Verilog

Mô tả ngắn: Bộ điều khiển DMA (Direct Memory Access Controller) được viết bằng Verilog cùng testbench và file sóng (VCD) để mô phỏng.

**Nội dung repository**
- **DMAC.v**: Top-level của DMA controller.
- **Controller.v**: Logic điều khiển (control unit).
- **core.v**, **datapath.v**: Thành phần xử lý dữ liệu và lõi thiết kế.
- **interface.v**: Giao diện giữa DMA và bus/thiết bị.
- **Ctrl_reg_file.v**: Thanh ghi điều khiển.
- **regn.v**: Mô-đun thanh ghi chung.
- **counter_n.v**: Bộ đếm n-bit.
- **dpmem.v**: Data memory (bộ nhớ dữ liệu dùng cho mô phỏng).
- **DMAC_tb.v**: Testbench chính để mô phỏng toàn bộ thiết kế.
- **DMAC.vcd**: File sóng (nếu đã chạy mô phỏng) — mở bằng GTKWave.
- **dma_sim/**, **dmac_sim/**: Thư mục mô phỏng (nếu có chứa các tập tin mô phỏng bổ trợ).

Yêu cầu trước khi chạy
- Icarus Verilog: `iverilog`, `vvp` (dùng để biên dịch & chạy).
- GTKWave: `gtkwave` (để xem file VCD).
- Trên macOS cài bằng Homebrew:

```bash
brew install icarus-verilog gtkwave
```

Hướng dẫn nhanh — chạy mô phỏng
1. Mở terminal, chuyển đến thư mục dự án:

```bash
# Thay bằng đường dẫn tới thư mục dự án trên máy của bạn, ví dụ:
cd path/to/DMAC_Verilog
# Hoặc nếu bạn đã clone repository và đang ở thư mục cha của `DMAC_Verilog`, dùng:
# cd DMAC_Verilog
```

2. Biên dịch testbench và các module (ví dụ dùng `DMAC_tb.v`):

```bash
iverilog -o dmac_sim DMAC_tb.v *.v
```

3. Chạy mô phỏng:

```bash
vvp dmac_sim
```

4. Mở file sóng (nếu testbench tạo `DMAC.vcd`):

```bash
gtkwave DMAC.vcd
```

Ghi chú: Nếu `DMAC_tb.v` đặt tên file VCD khác (ví dụ `dump.vcd`), thay `DMAC.vcd` bằng tên đó.

Kết quả mong đợi
- Khi chạy đúng, `DMAC_tb.v` sẽ in thông tin mô phỏng ra stdout (tuỳ testbench) và tạo file VCD chứa tín hiệu chính để phân tích.

Kiểm tra và khắc phục lỗi phổ biến
- Không thấy file VCD: mở `DMAC_tb.v` và kiểm tra có lệnh `$dumpfile("...")` và `$dumpvars` hay không.
- Lỗi biên dịch (mismatch module/port): kiểm tra tên module và file được truyền cho `iverilog` (bạn có thể biên dịch từng nhóm file để cô lập lỗi).
- Thiếu module: đảm bảo mọi file `.v` cần thiết có trong thư mục hoặc được liệt kê trong lệnh `iverilog`.

Gợi ý tiện dụng (tuỳ chọn)
- Tạo file `run_sim.sh` hoặc `Makefile` để tự động hóa các lệnh trên. Tôi có thể tạo giúp nếu bạn muốn.

Đóng góp
- Nếu bạn muốn tôi bổ sung:
	- bản README bằng tiếng Anh,
	- `Makefile` hoặc `run_sim.sh` để chạy mô phỏng nhanh,
	- mô tả chi tiết cho từng module (API, cổng vào/ra),
vui lòng trả lời yêu cầu tương ứng.

---
README được viết nhằm giúp người khác nhanh chóng hiểu và chạy mô phỏng `DMAC` trong repository này. Nếu muốn, tôi sẽ tiếp tục: tạo script chạy, hoặc chạy mô phỏng và gửi file VCD/ảnh chụp GTKWave.
