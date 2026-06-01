// Delayed Auto Shift (DAS) for button hold pulse
module DAS (
	input signal_in,
	input clk,
	input rst_n,
	output reg short_signal,
	output reg signal_out
);
	reg [26:0] counter; // 30-bit counter for 100,000,000 cycles
	reg [1:0] state; // 0: wait for press, 01: wait for release, 11: stay until next press

	// FSM for DAS
	always @(posedge clk, negedge rst_n) begin
		if (!rst_n) begin
			state <= 2'b00;
			short_signal <= 0;
			signal_out <= 0;
			counter <= 0;
		end else if (!signal_in) begin
			state <= 2'b00;
			short_signal <= 0;
			signal_out <= 0;
			counter <= 0;
		end else if (state == 2'b00) begin
			state <= 2'b01;
			short_signal <= 1;
			counter <= 0;
		end else if (state == 2'b01 && counter == 50_000_000) begin
			state <= 2'b11;
			signal_out <= 1;
			counter <= 0;
		end else if (state == 2'b11 && counter == 10_000_000) begin
			signal_out <= 1;
			counter <= 0;
		end else begin
			counter <= counter + 1;
			short_signal <= 0;
			signal_out <= 0;
		end
	end
endmodule