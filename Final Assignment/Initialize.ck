dac => WvOut recorder => blackhole;

me.dir() + "/Score.ck" => string synthPath;

Machine.add(synthPath) => float synthID;

me.dir() + "Final Presentation.wav" => recorder.wavFilename;

while( true )
{
    1::second => now;
}