# Optional offline speech bounces for the telephone and the quarter-inch recorder.
# Windows Chinese speech voices, no network service or microphone required.
param([string]$Pattern='*')
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Speech
$dir = Join-Path $PSScriptRoot 'raw'
New-Item -ItemType Directory -Path $dir -Force | Out-Null
$lines = @(
  @('v_call1','宁宁。','Huihui',-4),
  @('v_call2','柜台上那台相机，还会用吗？','Huihui',0),
  @('v_call3','替我，拍一张。看着墙上的白花。','Huihui',0),
  @('v_call4','洗出来，就能看见我了。','Huihui',-1),
  @('v_tape1','九月十七号。今天，是第十年。','Kangkang',3),
  @('v_tape2','宁宁。要是店里电话响了，千万别信。','Kangkang',3),
  @('v_tape3','那东西，学你妈说话。它一直在等人，给它按快门。','Kangkang',3),
  @('v_tape4','我把原底藏在镜子后面了。记住，找三朵白花。','Kangkang',3),
  @('v_tape5','那条路，回来的时候，跑。','Kangkang',2),
  @('v_whisper1','宁宁，回头。','Yaoyao',-3),
  @('v_whisper2','别动。','Huihui',-1),
  @('v_whisper3','一，二，三。','Yaoyao',-3),
  @('v_whisper4','过来。站在，妈妈旁边。','Huihui',0),
  @('v_whisper5','再拍，一张。','Huihui',0),
  @('v_whisper6','看镜头。','Yaoyao',-2),
  @('v_whisper7','别回头。','Kangkang',-3),
  @('v_whisper8','周宁。看这儿。','Huihui',2),
  @('v_whisper9','钥匙，在车篮里。','Huihui',0),
  @('v_whisper10','外面冷，快进来。','Huihui',-1),
  @('v_whisper11','轮到你了。','Yaoyao',-2),
  @('v_whisper12','拉我一把。','Huihui',-1),
  @('v_whisper13','我，一直都在。','Kangkang',2),
  @('v_whisper14','爸，我回来了。','Yaoyao',-1),
  @('v_memory1','宁宁。外头，还在下雨吗？','Huihui',-1),
  @('v_memory2','去年买的那件黄衫，还合身吗？','Huihui',0),
  @('v_memory3','答应你的毕业照，等妈出院了，咱们再拍。','Huihui',0),
  @('v_memory4','红伞在橱窗底下。回家的时候，记得带上。','Huihui',-1),
  @('b_01','九月十六号。夜里，十一点半。','Kangkang',2),
  @('b_02','宁宁。刚才有个姑娘，拿着你的取件联，来取照片。','Kangkang',3),
  @('b_03','她说，她也叫周宁。','Kangkang',2),
  @('b_04','我拿出你小学的毕业照，让她指给我看。','Kangkang',3),
  @('b_05','你猜，她指的是哪儿？','Kangkang',2),
  @('b_06','教室，最后一排，那扇窗户。','Kangkang',2),
  @('b_07','玻璃上，有个小小的倒影。','Kangkang',2),
  @('b_08','爸。你还在给谁，留口信啊？','Yaoyao',0),
  @('b_09','我都，回来十年了。','Yaoyao',-2)
)
$synth=New-Object System.Speech.Synthesis.SpeechSynthesizer
try {
    foreach ($line in $lines){
        if ($line[0] -notlike $Pattern) {continue}
        $file=Join-Path $dir ($line[0]+'.wav')
        $synth.SelectVoice("Microsoft "+$line[2])
        $synth.Rate=[int]$line[3]
        $synth.Volume=95
        $synth.SetOutputToWaveFile($file)
        $synth.Speak($line[1])
        $synth.SetOutputToNull()
        Get-Item -LiteralPath $file | Select-Object Name,Length
    }
} finally {$synth.Dispose()}
