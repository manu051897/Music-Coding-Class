me.dir() + "/Synth Sound.ck" => string synthPath;
me.dir() + "/Drone.ck" => string dronePath;

Machine.add(synthPath) => float synthID;
Machine.add(dronePath) => float droneID;