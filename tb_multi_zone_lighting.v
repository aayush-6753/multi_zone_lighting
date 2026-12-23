`timescale 1ns/1ps

module multi_zone_lighting_tb;

    reg sw1, sw2, sw3, sw4;
    wire led1, led2, led3, led4;
    wire led1_en, led2_en, led3_en, led4_en;

    reg [3:0] expected;

    integer i;
    integer errors;

    // Instantiate the design under test
    multi_zone_lighting dut (
        .sw1(sw1),
        .sw2(sw2),
        .sw3(sw3),
        .sw4(sw4),
        .led1(led1),
        .led2(led2),
        .led3(led3),
        .led4(led4),
        .led1_en(led1_en),
        .led2_en(led2_en),
        .led3_en(led3_en),
        .led4_en(led4_en)
    );

    initial begin

        // Generate waveform file
        $dumpfile("dump.vcd");
        $dumpvars(0, multi_zone_lighting_tb);

        errors = 0;

        $display("MULTI-ZONE LIGHTING SYSTEM");
        $display("Functional Verification");
        $display("---------------------------------------");
        $display("INPUT   EXPECTED   ACTUAL   RESULT");
        $display("---------------------------------------");

        // Test all 16 input combinations
        for (i = 0; i < 16; i = i + 1) begin

            {sw1, sw2, sw3, sw4} = i[3:0];

            // Expected inverted output
            expected = ~{sw1, sw2, sw3, sw4};

            #10;

            // Verify LED outputs and output enables
            if (({led1, led2, led3, led4} === expected) &&
                ({led1_en, led2_en,
                  led3_en, led4_en} === 4'b1111)) begin

                $display("%b      %b       %b     PASS",
                    {sw1, sw2, sw3, sw4},
                    expected,
                    {led1, led2, led3, led4});

            end else begin

                errors = errors + 1;

                $display("%b      %b       %b     FAIL",
                    {sw1, sw2, sw3, sw4},
                    expected,
                    {led1, led2, led3, led4});

            end
        end

        // Final simulation summary
        $display("---------------------------------------");
        $display("Total tests : 16");
        $display("Passed      : %0d", 16-errors);
        $display("Failed      : %0d", errors);

        if (errors == 0)
            $display("VERIFICATION SUCCESSFUL");
        else
            $display("VERIFICATION FAILED");

        $display("---------------------------------------");

        $finish;

    end

endmodule
