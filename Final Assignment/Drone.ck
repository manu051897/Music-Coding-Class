// Sound chain: send two sitars through a tone shaper, master volume, light reverb, and echo
Sitar sitar1;
Sitar sitar2;
LPF toneFilter;
Gain master => JCRev rev => Echo echo => dac;

sitar1 => toneFilter;
sitar2 => toneFilter;
toneFilter => master;

0.2 => rev.mix;
1::second => echo.max;
250::ms => echo.delay;
0.2 => echo.mix;
0.8 => master.gain;

// MIDI setup
MidiIn min;
MidiMsg msg;
0 => int port; // Change if your controller uses a different port number

// Open the MIDI port
if( !min.open(port) )
{
    <<< "ERROR: MIDI PORT did not open on port:", port >>>;
    me.exit();
}

// Shared values for the 4 knobs and signal bell (Event)
48.0 => float baseNote;     // Knob 1: starting low note
55.0 => float secondNote;   // Knob 2: starting second sitar note
900.0 => float brightness;  // Knob 3: starting tone brightness
0.2 => float spaceMix;    // Knob 4: starting room and echo amount
Event knobChange;

// Function: updates the sitar drone whenever a knob moves
fun void updateDrone()
{
    while( true )
    {
        knobChange => now; // Waits until a knob sends a broadcast

        Std.mtof(baseNote) => sitar1.freq; // Sets pitch for the first sitar
        Std.mtof(secondNote) => sitar2.freq; // Sets pitch for the second sitar
        brightness => toneFilter.freq; // Applies knob 3 to shape the tone
        spaceMix => rev.mix; // Applies knob 4 to room sound
        spaceMix => echo.mix; // Applies knob 4 to echo
    }
}

// Function: gently re-plucks the sitars so the drone stays ringing
fun void keepDroneAlive()
{
    while( true )
    {
        0.6 => sitar1.noteOn; // Gently plucks the first sitar
        0.4 => sitar2.noteOn; // Gently plucks the second sitar
        50::ms => now; // Waits before plucking again
    }
}

// Start both background functions
spork ~ updateDrone();
spork ~ keepDroneAlive();

// Main loop: listens to MIDI knob messages and broadcasts changes
while( true )
{
    min => now; // Waits until a message comes from the MIDI controller

    while( min.recv(msg) ) // Reads messages coming in from the controller
    {
        <<< msg.data1, msg.data2, msg.data3 >>>;
        msg.data1 => int status; // Data from controller for message type
        msg.data2 => int knobNum; // Which knob or control was turned
        msg.data3 => int knobVal; // Value from 0 to 127

        // Knob messages (176)
        if( status == 176 )
        {
            if( knobNum == 14 ) // Knob 1: base pitch (MIDI notes 36 to 60)
            {
                36.0 + (knobVal / 127.0) * 24.0 => baseNote;
                knobChange.broadcast();
            }
            else if( knobNum == 15 ) // Knob 2: second sitar pitch (MIDI notes 43 to 72)
            {
                43.0 + (knobVal / 127.0) * 29.0 => secondNote;
                knobChange.broadcast();
            }
            else if( knobNum == 16 ) // Knob 3: tone brightness (200 Hz to 3000 Hz)
            {
                200.0 + (knobVal / 127.0) * 2800.0 => brightness;
                knobChange.broadcast();
            }
            else if( knobNum == 17 ) // Knob 4: space and echo mix (0.0 to 0.8)
            {
                (knobVal / 127.0) * 0.8 => spaceMix;
                knobChange.broadcast();
            }
        }
    }
}