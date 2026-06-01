module SSD_Four(
    input clk,          // 100MHz
    input rst_n,        
    input [3:0] in3,    // AN3 最左
    input [3:0] in2,    // AN2
    input [3:0] in1,    // AN1
    input [3:0] in0,    // AN0 最右
	input [3:0] dp,     // 切換小數點，1 代表亮
	input [2:0] word3, // 選擇要不要在 AN3 顯示字母
	input [2:0] word2, // 選擇要不要在 AN2 顯示字母
	input [2:0] word1, // 選擇要不要在 AN1 顯示字母
	input [2:0] word0, // 選擇要不要在 AN0 顯示字母
    output reg [3:0] an,// 切換四顆燈
    output wire [7:0] SSD
);

    reg [16:0] clk_div;
    wire scan_clk = clk_div[16]; // 直接拿計數器高位元當 Clock

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
			clk_div <= 0;
		end else begin
            clk_div <= clk_div + 1;
        end
    end

	// 2-bit 計數器，從 0 數到 3 循環，對應四顆燈
    reg [1:0] scan_cnt; 
    always @(posedge scan_clk or negedge rst_n) begin
        if (!rst_n) begin
            scan_cnt <= 0;
        end else begin
            scan_cnt <= scan_cnt + 1;
        end
    end

    // 開關控制器
    reg [3:0] current_val;  // 現在這瞬間要翻譯的數字
	reg [2:0] current_word; // 現在這瞬間要翻譯的字母
    always @(*) begin
        case(scan_cnt)
            2'b00:   begin an = 4'b1110; current_val = in0;     current_word = word0;  end // 亮最右邊，吃 in0
            2'b01:   begin an = 4'b1101; current_val = in1;     current_word = word1;  end // 亮右二，吃 in1
            2'b10:   begin an = 4'b1011; current_val = in2;     current_word = word2;  end // 亮左二，吃 in2
            2'b11:   begin an = 4'b0111; current_val = in3;     current_word = word3;  end // 亮最左邊，吃 in3
            default: begin an = 4'b1111; current_val = 4'b0000; current_word = 3'b000; end
        endcase
    end

    // 內建七段顯示器解碼字典
    reg [7:0] SSD_tmp;
    always @(*) begin
        case(current_val)
            // {dp, g, f, e, d, c, b, a}, 逆時針從中間g轉出去，a 是最上方
            4'b0000: SSD_tmp = 8'b00111111; // 0
            4'b0001: SSD_tmp = 8'b00000110; // 1
            4'b0010: SSD_tmp = 8'b01011011; // 2
            4'b0011: SSD_tmp = 8'b01001111; // 3
            4'b0100: SSD_tmp = 8'b01100110; // 4
            4'b0101: SSD_tmp = 8'b01101101; // 5
            4'b0110: SSD_tmp = 8'b01111101; // 6
            4'b0111: SSD_tmp = 8'b00000111; // 7
            4'b1000: SSD_tmp = 8'b01111111; // 8
            4'b1001: SSD_tmp = 8'b01101111; // 9
            4'b1111: begin 
				case (current_word) // 0~7: L, d, o, r, E, n, F, A
				3'b000:  SSD_tmp = 8'b00111000; // L
				3'b001:  SSD_tmp = 8'b01011110; // d
				3'b010:  SSD_tmp = 8'b01011100; // o
				3'b011:  SSD_tmp = 8'b01010000; // r
				3'b100:  SSD_tmp = 8'b01111001; // E
				3'b101:  SSD_tmp = 8'b01010100; // n
				3'b110:  SSD_tmp = 8'b01110001; // F
				3'b111:  SSD_tmp = 8'b01110111; // A
				default: SSD_tmp = 8'b00000000;
				endcase
            end
			default: SSD_tmp = 8'b00000000;
        endcase
        SSD_tmp[7] = dp[scan_cnt]; 
    end
    assign SSD = ~SSD_tmp;
endmodule

