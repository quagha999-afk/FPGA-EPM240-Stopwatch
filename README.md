# Đồng hồ bấm giờ trên CPLD MAX II EPM240 (VHDL)

Thiết kế, mô phỏng và triển khai thực tế mạch **đồng hồ bấm giờ (`00:00` – `99:59`)** trên vi mạch **CPLD Intel/Altera MAX II `EPM240T100C5`** (240 LE, clock 50 MHz), điều khiển bằng **5 nút nhấn cơ học Active-Low** (`RESET`, `START/STOP`, `MODE`, `MIN+`, `SEC+`) và hiển thị trên **LED 7 đoạn 4 số Common Anode (`5461BS-1`)**.

## Tính năng chính
- Phạm vi hiển thị: **`00:00` – `99:59`**, độ phân giải **1 giây**.
- Hỗ trợ 2 chế độ: **đếm tiến** (mặc định sau reset, tự dừng ở `99:59`) và **đếm lùi** (tự dừng ngay khi về `00:00`, không cho phép chạy khi đang là `00:00`).
- Chống dội phím cơ học **20 ms** kết hợp đồng bộ 2 tầng Flip-Flop, dùng chung 1 bộ chia mẫu 1 ms cho 4 nút (`buttons.vhd`).
- Khóa các nút cài đặt (`MODE`, `MIN+`, `SEC+`) khi đồng hồ đang chạy (`running = '1'`).
- Lưu trực tiếp 4 chữ số BCD (`mt`, `mu`, `st`, `su`), giải mã 7 đoạn Common Anode bằng biểu thức Boolean rút gọn và mạch reset 1 Flip-Flop để tối ưu tài nguyên cho EPM240.

## Cấu trúc thư mục
```text
.
├── STOPWATCH_EPM240/
│   ├── source/          # Mã nguồn VHDL (stopwatch_hw, stopwatch_top, timebase, buttons, stopwatch_core, sevenseg_driver)
│   ├── simulation/      # Các testbench đơn vị và tích hợp toàn hệ thống (ModelSim)
│   └── quatus/          # Project Quartus II 14.0 (.qpf, .qsf, output_files/)
├── Thuc_hanh_EPM240/    # Bộ thực hành mô phỏng ModelSim (hoc.do, tb_compare.vhd, Doc_truoc.txt)
├── Bao_Cao_Do_An_Stopwatch_EPM240.docx
└── Bao_Cao_Do_An_Stopwatch_EPM240.pdf
```

## Bảng gán chân chính (`EPM240T100C5`, 3.3-V LVTTL)
- **Clock (50 MHz):** `PIN_12` (`clk`)
- **5 nút nhấn Active-Low (`WEAK_PULL_UP_RESISTOR = ON`):**
  - `PIN_21`: `btn_reset_raw` (RESET)
  - `PIN_26`: `btn_min_raw` (MIN+)
  - `PIN_27`: `btn_sec_raw` (SEC+)
  - `PIN_28`: `btn_start_raw` (START/STOP)
  - `PIN_29`: `btn_mode_raw` (MODE)
- **LED 7 đoạn `5461BS-1` (Common Anode):**
  - Các thanh `seg[7..0]` (DP, A, B, C, D, E, F, G): `PIN_92, PIN_99, PIN_100, PIN_97, PIN_98, PIN_95, PIN_96, PIN_91`
  - Chân chọn chữ số `digit_en[3..0]` (D1–D4): `PIN_89, PIN_90, PIN_87, PIN_88`

## Hướng dẫn chạy mô phỏng & biên dịch
- **Mô phỏng trên ModelSim-Altera:**
  ```tcl
  cd Thuc_hanh_EPM240
  do hoc.do
  ```
  Sau đó chạy từng testbench theo hướng dẫn trong `Thuc_hanh_EPM240/Doc_truoc.txt` (ví dụ `bai tb_system_sevenseg 3500 ms`).
- **Tổng hợp & nạp trên Quartus II 14.0:**
  Mở file `STOPWATCH_EPM240/quatus/STOPWATCH_EPM240.qpf`, kiểm tra cấu hình trong `stopwatch_hw.qsf` và nạp file `output_files/stopwatch_hw.pof` qua mạch nạp USB-Blaster (JTAG).
  *(Lưu ý: bản biên dịch tạo `stopwatch_hw.pof` chạy mạch thật dùng `SCAN_HZ = 1000` để vừa khít trong 240 LE.)*
