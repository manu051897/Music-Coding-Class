// Sound chain: send 6 sine wave voices through master volume, light reverb, and light echo to the speakers
100 => int sCap;
SinOsc s[sCap];
float slotFreq[sCap];
Gain master => JCRev rev => Echo echo => dac;

0.2 => rev.mix;
1::second => echo.max;
200::ms => echo.delay;
0.2 => echo.mix;
0.8 => master.gain;

// Keyboard input setup
MidiIn min;
MidiMsg msg;
0 => int port; // Change if your keyboard uses a different port number

// Open the keyboard port and start all voices quiet
if( !min.open(port) )
{
    <<< "ERROR: MIDI PORT did not open on port:", port >>>;
    me.exit();
}

for( 0 => int i; i < sCap; i++ )
{
    s[i] => master; // Connecting sound maker s to master volume
    0.0 => s[i].gain; // Setting gain of all sound makers to 0 so nothing plays at startup
    0.0 => slotFreq[i];
}

// Shared values and signal bell (Event)
0 => int sNoteEnd;
0 => int pianoNote;
0 => int pianoVelocity;
0 => int isNoteOn;
Event pianoPress;

// Function: waits for a broadcast and starts or stops a sine wave note
fun void playPiano()
{
    while( true )
    {
        pianoPress => now; // Waits until pianoPress is broadcast

        if( isNoteOn )
        {
            pianoNote + Math.random2f(-2, 2) => float randomNote; // Picks a nearby note at random
            Std.mtof(randomNote) => float hz; // Turns that note number into pitch
            hz => s[sNoteEnd].freq; // Sets pitch on the current slot
            hz => slotFreq[sNoteEnd]; // Remembers the pitch used in this slot
            0.2 => s[sNoteEnd].gain; // Turns that sound on
            (sNoteEnd + 1) % sCap => sNoteEnd; // Moves to the next slot and wraps back to 0 at the end
        }
        else
        {
            for( 0 => int i; i < sCap; i++ )
            {
                if( slotFreq[i] >= Std.mtof(pianoNote - 2) && slotFreq[i] <= Std.mtof(pianoNote + 2) ) // Checks if a slot holds a shifted note from this key
                {
                    0.0 => s[i].gain; // Turns that sound off
                    0.0 => slotFreq[i];
                }
            }
        }
    }
}

// Start the piano function running alongside the keyboard listener
spork ~ playPiano();

// Main Program
while( true )
{
    min => now; // Waits until a message comes from the keyboard

    while( min.recv(msg) ) // Reads messages coming in from the keyboard
    {
        <<< msg.data1, msg.data2, msg.data3 >>>;
        (msg.data1 & 0xF0) => int status; // Data from keyboard for key pressed or released

        if( status == 144 /* && msg.data3 > 0 */ )
        {
            msg.data2 => pianoNote;
            msg.data3 => pianoVelocity;
            1 => isNoteOn;
            pianoPress.broadcast(); // Wakes up playPiano() to start the note
        }
        else if( status == 128 /* || (status == 144 && msg.data3 == 0) */ )
        {
            msg.data2 => pianoNote;
            0 => pianoVelocity;
            0 => isNoteOn;
            pianoPress.broadcast(); // Wakes up playPiano() to stop the note
        }
    }
}