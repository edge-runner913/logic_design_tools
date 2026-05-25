`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/16 18:16:01
// Design Name: 
// Module Name: lab03_1
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module M125(
    input clk,
    input rst_n,
    output reg signal_out
);
    reg [26:0] counter;
    always @(posedge clk, negedge rst_n) begin
        signal_out <= 0;
        if (!rst_n) begin
            counter <= 0;
        end else if (counter == 25_000_000 - 1) begin 
            counter <= 0;
            signal_out <= 1;
        end else begin
            counter <= counter + 1;
        end 
    end
endmodule

module M25(
    input clk,
    input rst_n,
    output reg signal_out
);
    reg [26:0] counter;
    always @(posedge clk, negedge rst_n) begin
        signal_out <= 0;
        if (!rst_n) begin
            counter <= 0;
        end else if (counter == 25_000_000 - 1) begin 
            counter <= 0;
            signal_out <= 1;
        end else begin
            counter <= counter + 1;
        end 
    end
endmodule

module M50(
    input clk,
    input rst_n,
    output reg signal_out
);
    reg [26:0] counter;
    always @(posedge clk, negedge rst_n) begin
        signal_out <= 0;
        if (!rst_n) begin
            counter <= 0;
        end else if (counter == 50_000_000 - 1) begin 
            counter <= 0;
            signal_out <= 1;
        end else begin
            counter <= counter + 1;
        end 
    end
endmodule

// square wave generator for 1Hz
module to1Hz (
	input clk,
    input rst_n,
    output reg out
);
	wire signal_out;
	M50 m50_inst (
		.clk(clk),
		.rst_n(rst_n),
		.signal_out(signal_out)
	);

	always @(posedge clk, negedge rst_n) begin
		if (!rst_n) begin
			out <= 0;
		end else if (signal_out == 1'b1) begin
			out <= ~out; // 當收到 M50 傳來的 clock ，翻轉輸出
		end // 如果 signal_out 是 0，out 就會自動保持原狀態，不需要特別處理
	end
endmodule

// pulse generator for 1Hz
module M100(
    input clk,
    input rst_n,
    output reg signal_out
);
    reg [26:0] counter;
    always @(posedge clk, negedge rst_n) begin
        signal_out <= 0;
        if (!rst_n) begin
            counter <= 0;
        end else if (counter == 100_000_000 - 1) begin 
            counter <= 0;
            signal_out <= 1;
        end else begin
            counter <= counter + 1;
        end 
    end
endmodule

module HalfHz (
	input clk,
    input rst_n,
    output reg out
);
	wire signal_out;
	M100 m100_inst (
		.clk(clk),
		.rst_n(rst_n),
		.signal_out(signal_out)
	);

	always @(posedge clk, negedge rst_n) begin
		if (!rst_n) begin
			out <= 0;
		end else if (signal_out == 1'b1) begin
			out <= ~out; // 當收到 M100 傳來的 clock ，翻轉輸出
		end // 如果 signal_out 是 0，out 就會自動保持原狀態，不需要特別處理
	end
endmodule

module to2Hz (
	input clk,
    input rst_n,
    output reg out
);
	wire signal_out;
	M25 m25_inst (
		.clk(clk),
		.rst_n(rst_n),
		.signal_out(signal_out)
	);

	always @(posedge clk, negedge rst_n) begin
		if (!rst_n) begin
			out <= 0;
		end else if (signal_out == 1'b1) begin
			out <= ~out; // 當收到 M25 傳來的 clock ，翻轉輸出
		end // 如果 signal_out 是 0，out 就會自動保持原狀態，不需要特別處理
	end
endmodule
