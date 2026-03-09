// 楽器1: キックドラム風（低音）
SinOsc kick => ADSR kEnv => dac;
kEnv.set(0.001::second, 0.1::second, 0, 0.1::second);

// 楽器2: ピコピコ音（高音）
TriOsc s[3] => ADSR lEnv => dac;
lEnv.set(0.01::second, 0.1::second, 0.2, 0.1::second);

Gain master => dac;
0.3 => master.gain;

for( 0 => int i; i < s.size(); i++ ) {
    s[i] => master; // 全員をマスターボリュームへ
}

// 1 = 鳴らす、0 = 休み
[ 1, 0, 1, 0, 1, 0, 1, 0 ] @=> int kickPattern[];

// 和音の楽譜データ（C -> F -> G -> C）
[
    [60, 64, 67], // C Major
    [65, 69, 72], // F Major
    [67, 71, 74], // G Major
    [60, 64, 67]  // C Major
] @=> int chords[][];

// テンポ設定
0.2::second => dur step;

// ドラムエンジン
fun void drumLoop() {
    while(true) {
        for(0 => int i; i < kickPattern.size(); i++) {
            if(kickPattern[i] == 1) {
                50 => kick.freq; // 低い音
                1 => kEnv.keyOn;
            }
            step => now;
            1 => lEnv.keyOff;
        }
    }
}

// メロディエンジン
fun void leadLoop() {
    // 演奏ループ
    while( true ) {
        for( 0 => int i; i < chords.size(); i++ ) {
        
            // 3つの音源それぞれに、配列の音を割り当てる
            for( 0 => int j; j < s.size(); j++ ) {
                Std.mtof(chords[i][j]) => s[j].freq;
            }
        
            0.4::second => now;
        }
    }
}

// 実行！
spork ~ drumLoop();
spork ~ leadLoop();

// メインスレッドを維持
while(true) 1::day => now;