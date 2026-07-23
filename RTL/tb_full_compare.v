`timescale 1ns/1ps

module tb_full_compare;

    parameter R = 512;
    parameter NUM_INPUT_BITS   = 25600;  // must match MATLAB export (OSR * num_output_samples)
    parameter NUM_OUT_SAMPLES  = 50;
    parameter PIPELINE_LATENCY = 3;      // comb1->comb2->comb3 latency, in valid pulses

    parameter TOLERANCE        = 2;      // allowed +-LSB difference from rounding

    reg clk, rst, bit_in;
    wire signed [19:0] data_out;
    wire out_valid;

    top_cic_filter #(.R(R)) dut (
        .clk(clk), .rst(rst), .bit_in(bit_in),
        .data_out(data_out), .out_valid(out_valid)
    );

    always #5 clk = ~clk;

    reg bitstream [0:NUM_INPUT_BITS-1];
    integer golden [0:NUM_OUT_SAMPLES-1];
    integer captured [0:NUM_OUT_SAMPLES-1];

    integer i, out_count, mismatches;
    integer fid, scan_ok;

    initial begin
        clk = 0; rst = 1; bit_in = 0;
        out_count = 0;
        mismatches = 0;

        $dumpfile("full_compare.vcd");
        $dumpvars(0, tb_full_compare);

        // Load input bitstream (one 0/1 per line)
        $readmemb("modulator_bitstream.txt", bitstream);

        // Load golden reference (signed decimal, one per line)
        fid = $fopen("golden_output.txt", "r");
        if (fid == 0) begin
            $display("ERROR: could not open golden_output.txt");
            $finish;
        end
        for (i = 0; i < NUM_OUT_SAMPLES; i = i + 1) begin
            scan_ok = $fscanf(fid, "%d\n", golden[i]);
        end
        $fclose(fid);

        repeat (2) @(posedge clk);
        rst = 0;

        // Feed every input bit, capture output whenever out_valid pulses
           for (i = 0; i < NUM_INPUT_BITS; i = i + 1) begin
            bit_in = bitstream[i];
            @(posedge clk);
            @(negedge clk);
            if (out_valid) begin
                 $display("sample=%0d int3=%0d comb1=%0d comb2=%0d comb3=%0d data_out=%0d",
          out_count+1, dut.int3_out, dut.comb1_out, dut.comb2_out, dut.comb3_out, data_out);
                captured[out_count] = data_out;
                out_count = out_count + 1;
            end
            
        end

        $display("Captured %0d output samples (expected %0d)", out_count, NUM_OUT_SAMPLES);
    
        // Compare, skipping the first PIPELINE_LATENCY samples which are
        // still filling the comb pipeline and won't match steady-state data
        // Compare, shifting the golden index to account for pipeline delay
        for (i = PIPELINE_LATENCY; i < out_count; i = i + 1) begin
            if ((captured[i] - golden[i - PIPELINE_LATENCY] > TOLERANCE) ||
                (captured[i] - golden[i - PIPELINE_LATENCY] < -TOLERANCE)) begin
                $display("MISMATCH at sample %0d: RTL=%0d  golden=%0d  (diff=%0d)",
                          i, captured[i], golden[i - PIPELINE_LATENCY], captured[i]-golden[i - PIPELINE_LATENCY]);
                mismatches = mismatches + 1;
            end
        end

        if (mismatches == 0)
            $display(">>> PASS: all samples (after pipeline fill) match within tolerance <<<");
        else
            $display(">>> FAIL: %0d mismatches found <<<", mismatches);

        $finish;
    end

endmodule
