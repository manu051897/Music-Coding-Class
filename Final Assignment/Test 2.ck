
// Sound Chain
4 => int a;
SinOsc s[a];
for (int i = 0, i < a - 1 , i++)
{
    s[i] => dac;
    0 => s[i].gain;
}

// MIDI Setup
MidiIn min;
MidiMsg msg;

0 => int port;

if (!min.open(port))
{
    <<< "Failed to open MIDI port", port >>>; // Failed print if port does not load
    me.exit(); // End program if it does not work
}


// Main program
while( true )
    {
        min => now; // Waits until a message comes from the keyboard

        while( min.recv(msg) ) // Reads messages coming in from the keyboard
        {
            msg.data2 => int note; // Data from keyboard for which note is played
            msg.data3 => int vel; // How hard the keyboard key is pressed    
        
            if( msg.data1 == 144 ) // If key pressed down
            {

            }

            else if( msg.data1 == 128 ) // If key released
            {

            }
        }
    }