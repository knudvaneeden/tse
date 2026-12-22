using System;
using System.IO;
using System.Text;
using System.Drawing;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Windows.Forms;
class ChessPosition {
 public char[] B="RNBQKBNRPPPPPPPP................................pppppppprnbqkbnr".ToCharArray();public int Side=1,Ep=-1,Halfmove=0;public bool WK=true,WQ=true,BK=true,BQ=true;
 public struct Move {public int F,T;public char P;public Move(int f,int t,char p){F=f;T=t;P=p;}}
 public ChessPosition Copy(){var p=(ChessPosition)MemberwiseClone();p.B=(char[])B.Clone();return p;}
 public static int Owner(char c){return c>='A'&&c<='Z'?1:c>='a'&&c<='z'?-1:0;}
 static bool Inside(int x,int y){return x>=0&&x<8&&y>=0&&y<8;}
 public bool Attacked(int sq,int enemy){int x=sq%8,y=sq/8;for(int f=0;f<64;f++){char c=B[f];if(Owner(c)!=enemy)continue;int dx=x-f%8,dy=y-f/8,ax=Math.Abs(dx),ay=Math.Abs(dy);char k=char.ToUpperInvariant(c);if(k=='P'){if(ax==1&&dy==enemy)return true;continue;}if(k=='N'){if(ax*ay==2)return true;continue;}if(k=='K'){if(Math.Max(ax,ay)==1)return true;continue;}if(!((k=='B'&&ax==ay&&ax>0)||(k=='R'&&(dx==0||dy==0)&&(ax+ay)>0)||(k=='Q'&&((ax==ay&&ax>0)||((dx==0||dy==0)&&(ax+ay)>0)))))continue;int sx=Math.Sign(dx),sy=Math.Sign(dy),a=f%8+sx,b=f/8+sy;bool clear=true;while(a!=x||b!=y){if(B[b*8+a]!='.'){clear=false;break;}a+=sx;b+=sy;}if(clear)return true;}return false;}
 public bool Check(int side){int k=Array.IndexOf(B,side==1?'K':'k');return k<0||Attacked(k,-side);}
 bool Pseudo(Move m){if(m.F<0||m.F>=64||m.T<0||m.T>=64||m.F==m.T)return false;char c=B[m.F],target=B[m.T],k=char.ToUpperInvariant(c);if(Owner(c)!=Side||Owner(target)==Side||char.ToUpperInvariant(target)=='K')return false;int dx=m.T%8-m.F%8,dy=m.T/8-m.F/8,ax=Math.Abs(dx),ay=Math.Abs(dy);
 if(k=='P'){if(m.T/8==0||m.T/8==7){if("QRBN".IndexOf(m.P)<0)return false;}else if(m.P!='\0')return false;if(dx==0){if(target!='.')return false;if(dy==Side)return true;return dy==2*Side&&m.F/8==(Side==1?1:6)&&B[m.F+8*Side]=='.';}return ax==1&&dy==Side&&(Owner(target)==-Side||(m.T==Ep&&target=='.'&&B[m.T-8*Side]==(Side==1?'p':'P')));}
 if(m.P!='\0')return false;if(k=='N')return ax*ay==2;
 if(k=='K'){if(Math.Max(ax,ay)==1)return true;int home=Side==1?4:60;if(m.F!=home||dy!=0||ax!=2||Check(Side))return false;bool right=dx>0,allowed=Side==1?(right?WK:WQ):(right?BK:BQ);int rook=home+(right?3:-4),step=right?1:-1;if(!allowed||B[rook]!=(Side==1?'R':'r'))return false;for(int t=home+step;t!=rook;t+=step)if(B[t]!='.')return false;var p=Copy();p.B[home]='.';p.B[home+step]=c;return !p.Attacked(home+step,-Side);}
 bool line=(k=='B'&&ax==ay)||(k=='R'&&(dx==0||dy==0))||(k=='Q'&&(ax==ay||dx==0||dy==0));if(!line)return false;int sx=Math.Sign(dx),sy=Math.Sign(dy),x=m.F%8+sx,y=m.F/8+sy;while(x!=m.T%8||y!=m.T/8){if(!Inside(x,y)||B[y*8+x]!='.')return false;x+=sx;y+=sy;}return true;}
 public bool Legal(Move m){if(!Pseudo(m))return false;var p=Copy();p.Apply(m);return !p.Check(Side);}
 public void Apply(Move m){char c=B[m.F],target=B[m.T];int side=Side;Halfmove=(char.ToUpperInvariant(c)=='P'||target!='.')?0:Halfmove+1;if(char.ToUpperInvariant(c)=='P'&&m.F%8!=m.T%8&&target=='.')B[m.T-8*side]='.';B[m.F]='.';B[m.T]=m.P=='\0'?c:(side==1?m.P:char.ToLowerInvariant(m.P));if(char.ToUpperInvariant(c)=='K'&&Math.Abs(m.T-m.F)==2){bool right=m.T>m.F;int rook=m.F+(right?3:-4);B[m.F+(right?1:-1)]=B[rook];B[rook]='.';}
 if(m.F==4)WK=WQ=false;if(m.F==60)BK=BQ=false;if(m.F==0||m.T==0)WQ=false;if(m.F==7||m.T==7)WK=false;if(m.F==56||m.T==56)BQ=false;if(m.F==63||m.T==63)BK=false;Ep=char.ToUpperInvariant(c)=='P'&&Math.Abs(m.T-m.F)==16?(m.F+m.T)/2:-1;Side=-Side;}
 public List<Move> Moves(){var list=new List<Move>();for(int f=0;f<64;f++)if(Owner(B[f])==Side)for(int t=0;t<64;t++){if(char.ToUpperInvariant(B[f])=='P'&&(t/8==0||t/8==7)){foreach(char p in "QRBN"){var m=new Move(f,t,p);if(Legal(m))list.Add(m);}}else{var m=new Move(f,t,'\0');if(Legal(m))list.Add(m);}}return list;}
 public string Key(){return new string(B)+Side+":"+Ep+":"+WK+WQ+BK+BQ;}
 public static int Value(char c){switch(char.ToUpperInvariant(c)){case 'P':return 100;case 'N':return 320;case 'B':return 330;case 'R':return 500;case 'Q':return 900;case 'K':return 20000;}return 0;}
 public ChessPosition.Move Best(List<Move> list,Random rng){Move best=list[0];int high=int.MinValue;foreach(Move m in list){var p=Copy();int value=Value(B[m.T])*10;p.Apply(m);int moved=Value(p.B[m.T]);if(p.Attacked(m.T,p.Side))value-=moved*8;if(p.Check(p.Side))value+=30;if(m.P!='\0')value+=8000;value+=(7-Math.Abs(2*(m.T%8)-7)-Math.Abs(2*(m.T/8)-7))*3+rng.Next(9);if(p.Moves().Count==0)value=p.Check(p.Side)?1000000:0;if(value>high){high=value;best=m;}}return best;}
}
// UCI adapter. Each search owns its process; no engine is shared with another game.
class StockfishUci {
 public static string MoveText(ChessPosition.Move m){return Square(m.F)+Square(m.T)+(m.P=='\0'?"":char.ToLowerInvariant(m.P).ToString());}
 static string Square(int n){return ((char)('a'+n%8)).ToString()+((char)('1'+n/8)).ToString();}
 public static ChessPosition.Move ParseMove(string text){if(text==null||(text.Length!=4&&text.Length!=5)||text[0]<'a'||text[0]>'h'||text[2]<'a'||text[2]>'h'||text[1]<'1'||text[1]>'8'||text[3]<'1'||text[3]>'8'||(text.Length==5&&"qrbn".IndexOf(text[4])<0))throw new Exception("Invalid Stockfish move: "+text);return new ChessPosition.Move((text[1]-'1')*8+text[0]-'a',(text[3]-'1')*8+text[2]-'a',text.Length==5?char.ToUpperInvariant(text[4]):'\0');}
 public static string Best(string executable,string moves,int milliseconds,int skill,int threads,int hash,System.Threading.CancellationToken cancel){
  using(var process=new System.Diagnostics.Process()){
   process.StartInfo=new System.Diagnostics.ProcessStartInfo{FileName=executable,WorkingDirectory=Path.GetDirectoryName(executable),UseShellExecute=false,CreateNoWindow=true,RedirectStandardInput=true,RedirectStandardOutput=true,RedirectStandardError=true};
   // Drain both streams asynchronously; info lines never accumulate in memory.
   var lines=new System.Collections.Concurrent.BlockingCollection<string>(64);
   string waiting="uciok";object gate=new object();
   process.OutputDataReceived+=delegate(object sender,System.Diagnostics.DataReceivedEventArgs e){lock(gate){if(e.Data==null){lines.TryAdd("!exit");return;}if(e.Data==waiting||(waiting=="bestmove"&&e.Data.StartsWith("bestmove ")))lines.TryAdd(e.Data);}};
   process.ErrorDataReceived+=delegate{};
   try{
    cancel.ThrowIfCancellationRequested();process.Start();process.BeginOutputReadLine();process.BeginErrorReadLine();
    using(cancel.Register(delegate{try{if(!process.HasExited)process.Kill();}catch{}})){
     process.StandardInput.AutoFlush=true;
     process.StandardInput.WriteLine("uci");Wait(lines,10000,cancel);
     process.StandardInput.WriteLine("setoption name Threads value "+threads);
     process.StandardInput.WriteLine("setoption name Hash value "+hash);
     process.StandardInput.WriteLine("setoption name Skill Level value "+skill);
     process.StandardInput.WriteLine("ucinewgame");
     lock(gate){waiting="readyok";}process.StandardInput.WriteLine("isready");Wait(lines,10000,cancel);
     process.StandardInput.WriteLine("position startpos"+(moves.Length==0?"":" moves "+moves));
     lock(gate){waiting="bestmove";}process.StandardInput.WriteLine("go movetime "+milliseconds);
     string reply=Wait(lines,milliseconds+10000,cancel);
     string[] parts=reply.Split(new char[]{' '},StringSplitOptions.RemoveEmptyEntries);
     if(parts.Length<2)throw new Exception("Stockfish did not return a move.");
     process.StandardInput.WriteLine("quit");return parts[1];
    }
   }finally{try{if(!process.HasExited){process.Kill();process.WaitForExit(1000);}}catch{}process.Close();}
  }
 }
 static string Wait(System.Collections.Concurrent.BlockingCollection<string> lines,int timeout,System.Threading.CancellationToken cancel){string line;if(!lines.TryTake(out line,timeout,cancel))throw new Exception("Stockfish response timed out.");cancel.ThrowIfCancellationRequested();if(line=="!exit")throw new Exception("Stockfish exited unexpectedly. Check the executable and CPU compatibility.");return line;}
}

class ChessPgn {
 public static string San(ChessPosition board,ChessPosition.Move move){
  char kind=char.ToUpperInvariant(board.B[move.F]);bool capture=board.B[move.T]!='.'||(kind=='P'&&move.F%8!=move.T%8);
  string san="";
  if(kind=='K'&&Math.Abs(move.T-move.F)==2)san=move.T>move.F?"O-O":"O-O-O";
  else{
   if(kind!='P'){
    san=kind.ToString();bool other=false,sameFile=false,sameRank=false;
    foreach(var candidate in board.Moves())if(candidate.F!=move.F&&candidate.T==move.T&&char.ToUpperInvariant(board.B[candidate.F])==kind){other=true;sameFile|=candidate.F%8==move.F%8;sameRank|=candidate.F/8==move.F/8;}
    if(other){if(!sameFile)san+=(char)('a'+move.F%8);else if(!sameRank)san+=(char)('1'+move.F/8);else san+=((char)('a'+move.F%8)).ToString()+(char)('1'+move.F/8);}
   }else if(capture)san+=((char)('a'+move.F%8)).ToString();
   if(capture)san+="x";san+=((char)('a'+move.T%8)).ToString()+(char)('1'+move.T/8);if(move.P!='\0')san+="="+move.P;
  }
  var after=board.Copy();after.Apply(move);if(after.Check(after.Side))san+=after.Moves().Count==0?"#":"+";return san;
 }
 static string Tag(string name,string value){return "["+name+" \""+value.Replace("\\","\\\\").Replace("\"","\\\"").Replace("\r"," ").Replace("\n"," ")+"\"]\r\n";}
 public static string Export(List<string> moves,string white,string black,DateTime date,string result){
  var text=new StringBuilder();text.Append(Tag("Event","Chess Replay computer game"));text.Append(Tag("Site","Local"));text.Append(Tag("Date",date.ToString("yyyy.MM.dd",System.Globalization.CultureInfo.InvariantCulture)));text.Append(Tag("Round","-"));text.Append(Tag("White",white));text.Append(Tag("Black",black));text.Append(Tag("Result",result));text.Append("\r\n");
  int column=0;for(int i=0;i<moves.Count;i++){string token=(i%2==0?(i/2+1).ToString()+". ":"")+moves[i];if(column>0&&column+token.Length+1>78){text.Append("\r\n");column=0;}if(column>0){text.Append(' ');column++;}text.Append(token);column+=token.Length;}
  if(column>0&&column+result.Length+1>78){text.Append("\r\n");column=0;}if(column>0)text.Append(' ');text.Append(result);text.Append("\r\n\r\n");return text.ToString();
 }
 public static void SelfTest(){
  var board=new ChessPosition();var moves=new List<string>();string[] input={"e2e4","e7e5","g1f3","b8c6","f1b5"},expected={"e4","e5","Nf3","Nc6","Bb5"};for(int i=0;i<input.Length;i++){var m=StockfishUci.ParseMove(input[i]);string san=San(board,m);if(san!=expected[i])throw new Exception("SAN: "+san);moves.Add(san);board.Apply(m);}string pgn=Export(moves,"White","Stockfish",new DateTime(2026,12,22),"*");if(!pgn.Contains("1. e4 e5 2. Nf3 Nc6 3. Bb5 *")||!pgn.Contains("[Result \"*\"]"))throw new Exception("PGN export");
  board=new ChessPosition();foreach(string t in new string[]{"f2f3","e7e5","g2g4"})board.Apply(StockfishUci.ParseMove(t));if(San(board,StockfishUci.ParseMove("d8h4"))!="Qh4#")throw new Exception("SAN mate");
  board=new ChessPosition();board.B=new string('.',64).ToCharArray();board.B[4]='K';board.B[60]='k';board.B[7]='R';if(San(board,new ChessPosition.Move(4,6,'\0'))!="O-O")throw new Exception("SAN castle");
  board=new ChessPosition();board.B=new string('.',64).ToCharArray();board.B[4]='K';board.B[60]='k';board.B[1]=board.B[5]='N';if(San(board,new ChessPosition.Move(1,11,'\0'))!="Nbd2")throw new Exception("SAN disambiguation");
  board=new ChessPosition();foreach(string t in new string[]{"e2e4","a7a6","e4e5","d7d5"})board.Apply(StockfishUci.ParseMove(t));if(San(board,StockfishUci.ParseMove("e5d6"))!="exd6")throw new Exception("SAN en passant");
  board=new ChessPosition();board.B=new string('.',64).ToCharArray();board.B[4]='K';board.B[60]='k';board.B[48]='P';if(San(board,new ChessPosition.Move(48,56,'Q'))!="a8=Q+")throw new Exception("SAN promotion");
 }
}

class ChessPlay : Form {
 [DllImport("kernel32.dll",CharSet=CharSet.Unicode)] static extern uint GetPrivateProfileString(string s,string k,string d,StringBuilder b,uint n,string path);
 ChessPosition pos=new ChessPosition();int human,selected=-1,dragging=-1,lastF=-1,lastT=-1;bool ended=false,thinking=false,flipped;string status="";Point mouse;Random rng=new Random();Timer clock=new Timer();Dictionary<string,int> seen=new Dictionary<string,int>();Font pieces;bool unicode;Color lightSquare,darkSquare;
 bool useStockfish;int generation;System.Threading.CancellationTokenSource searchCancel;List<string> uciMoves=new List<string>();
 List<string> sanMoves=new List<string>();DateTime gameStarted=DateTime.Now;string gameResult="*";ListBox movePanel=new ListBox();Label resultPanel=new Label();bool saving;
 string OpponentName(){return useStockfish?"Stockfish":"Basic local opponent";}
 void CreateMovePanel(){
  var title=new Label{Text="Moves played",Left=570,Top=50,Width=245,Height=24,Font=new Font(Font,FontStyle.Bold)};Controls.Add(title);
  Controls.Add(new Label{Text="     White        Black",Left=570,Top=76,Width=260,Height=20,Font=new Font("Consolas",10)});
  movePanel.Left=570;movePanel.Top=98;movePanel.Width=260;movePanel.Height=430;movePanel.Font=new Font("Consolas",10);movePanel.HorizontalScrollbar=true;movePanel.IntegralHeight=false;Controls.Add(movePanel);
  resultPanel.Left=570;resultPanel.Top=538;resultPanel.Width=260;resultPanel.Height=28;Controls.Add(resultPanel);
  var save=new Button{Text="Save PGN... (Ctrl+S)",Left=570,Top=576,Width=260,Height=30};save.Click+=delegate{SavePgn();};Controls.Add(save);UpdateMovePanel();
 }
 void UpdateMovePanel(){movePanel.BeginUpdate();movePanel.Items.Clear();for(int i=0;i<sanMoves.Count;i+=2)movePanel.Items.Add(string.Format("{0,3}. {1,-12} {2}",i/2+1,sanMoves[i],i+1<sanMoves.Count?sanMoves[i+1]:""));if(movePanel.Items.Count>0)movePanel.TopIndex=movePanel.Items.Count-1;movePanel.EndUpdate();resultPanel.Text="Result: "+gameResult+(gameResult=="*"?" (unfinished)":"");}
 void SavePgn(){if(saving)return;saving=true;try{
  // Capture before the modal picker: engine replies may arrive while it is open.
  string data=ChessPgn.Export(new List<string>(sanMoves),human==1?"Player":OpponentName(),human==-1?"Player":OpponentName(),gameStarted,gameResult);
  string folder=Environment.ExpandEnvironmentVariables(Ini("savedGamesDirectory","SAVEDGAMES"));if(!Path.IsPathRooted(folder))folder=Path.Combine(AppDomain.CurrentDomain.BaseDirectory,folder);Directory.CreateDirectory(folder);
  using(var picker=new SaveFileDialog{Title="Save played game as PGN",Filter="PGN chess game (*.pgn)|*.pgn",DefaultExt="pgn",AddExtension=true,OverwritePrompt=true,RestoreDirectory=true,InitialDirectory=Path.GetFullPath(folder),FileName="chessgame_"+gameStarted.ToString("yyyyMMdd_HHmmss")+".pgn"}){
   if(picker.ShowDialog(this)!=DialogResult.OK)return;File.WriteAllText(picker.FileName,data,new UTF8Encoding(false));MessageBox.Show(this,"PGN saved:\n"+picker.FileName,"Chess Replay",MessageBoxButtons.OK,MessageBoxIcon.Information);
  }
 }catch(Exception ex){MessageBox.Show(this,"Could not save PGN:\n"+ex.Message,"Chess Replay",MessageBoxButtons.OK,MessageBoxIcon.Warning);}finally{saving=false;}}

 const int Cell=64,Left=30,Top=50;
 string Ini(string key,string def){var b=new StringBuilder(2048);GetPrivateProfileString("chessreplay",key,def,b,2048,Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"chessreplay.ini"));return b.ToString();}
 Color SquareColor(string key,Color def){string text=Ini(key,"default").Trim();string hex=text.StartsWith("#")?text.Substring(1):text;int rgb;if(hex.Length==6&&int.TryParse(hex,System.Globalization.NumberStyles.HexNumber,System.Globalization.CultureInfo.InvariantCulture,out rgb))return Color.FromArgb((rgb>>16)&255,(rgb>>8)&255,rgb&255);string name=text.Replace(" ","");Color color=Color.FromName(name);return color.IsKnownColor&&color.A==255?color:def;}
 public ChessPlay(int side,bool stockfish){useStockfish=stockfish;human=side;flipped=side==-1;lightSquare=SquareColor("lightSquareColor",Color.FromArgb(238,238,210));darkSquare=SquareColor("darkSquareColor",Color.FromArgb(118,150,86));unicode=Ini("pieceStyle","unicode")=="unicode";pieces=new Font(Ini("unicodeFont","Segoe UI Symbol"),46,GraphicsUnit.Pixel);Text="Chess Replay - Play against "+(useStockfish?"Stockfish":"basic computer");ClientSize=new Size(850,625);FormBorderStyle=FormBorderStyle.FixedSingle;MaximizeBox=false;DoubleBuffered=true;KeyPreview=true;seen[pos.Key()]=1;CreateMovePanel();
 MouseDown+=Down;MouseMove+=delegate(object o,MouseEventArgs e){mouse=e.Location;if(dragging>=0)Invalidate();};MouseUp+=Up;KeyDown+=delegate(object o,KeyEventArgs e){if(e.Control&&e.KeyCode==Keys.S){e.SuppressKeyPress=true;SavePgn();return;}if(e.KeyCode==Keys.Escape)Close();if(e.KeyCode==Keys.F)flipped=!flipped;if(e.KeyCode==Keys.N)NewGame();Invalidate();};FormClosed+=delegate{clock.Stop();CancelSearch();pieces.Dispose();};clock.Interval=200;clock.Tick+=delegate{ComputerTurn();};clock.Start();Assess();}
 int SettingInt(string key,int def,int min,int max){int n;return int.TryParse(Ini(key,def.ToString()),out n)?Math.Max(min,Math.Min(max,n)):def;}
 string EnginePath(){string path=Environment.ExpandEnvironmentVariables(Ini("stockfishPath","stockfish.exe").Trim().Trim('"'));if(!Path.IsPathRooted(path))path=Path.Combine(AppDomain.CurrentDomain.BaseDirectory,path);return Path.GetFullPath(path);}
 void CancelSearch(){generation++;if(searchCancel!=null){searchCancel.Cancel();searchCancel=null;}thinking=false;}
 void ComputerTurn(){if(ended||thinking||pos.Side==human)return;if(!useStockfish){var moves=pos.Moves();if(moves.Count>0)Play(pos.Best(moves,rng));else Assess();Invalidate();return;}
  string path;try{path=EnginePath();if(!File.Exists(path))throw new Exception("Stockfish not found. Set stockfishPath in chessreplay.ini to its full executable path (or place stockfish.exe beside chessplay.exe).");}catch(Exception ex){ended=true;status="Stockfish unavailable - N retries";MessageBox.Show(this,ex.Message,"Stockfish",MessageBoxButtons.OK,MessageBoxIcon.Warning);Invalidate();return;}
  int ms=SettingInt("stockfishMoveTimeMs",1000,100,60000),skill=SettingInt("stockfishSkillLevel",10,0,20),threads=SettingInt("stockfishThreads",1,1,16),hash=SettingInt("stockfishHashMB",32,1,512);
  thinking=true;status="Stockfish thinking...";Invalidate();var snapshot=pos.Copy();string history=string.Join(" ",uciMoves.ToArray());int current=generation;var cancellation=new System.Threading.CancellationTokenSource();searchCancel=cancellation;
  System.Threading.ThreadPool.QueueUserWorkItem(delegate{string answer=null,error=null;try{answer=StockfishUci.Best(path,history,ms,skill,threads,hash,cancellation.Token);}catch(OperationCanceledException){}catch(Exception ex){error=ex.Message;}
   if(!cancellation.IsCancellationRequested){try{BeginInvoke((MethodInvoker)delegate{try{if(current!=generation||IsDisposed)return;thinking=false;searchCancel=null;if(error!=null){ended=true;status="Stockfish error - N retries";MessageBox.Show(this,error,"Stockfish",MessageBoxButtons.OK,MessageBoxIcon.Warning);}else{try{var move=StockfishUci.ParseMove(answer);if(!snapshot.Legal(move)||!pos.Legal(move))throw new Exception("Stockfish returned an illegal move: "+answer);Play(move);}catch(Exception ex){ended=true;status="Stockfish move rejected - N retries";MessageBox.Show(this,ex.Message,"Stockfish",MessageBoxButtons.OK,MessageBoxIcon.Warning);}}Invalidate();}finally{cancellation.Dispose();}});}catch(InvalidOperationException){cancellation.Dispose();}}else cancellation.Dispose();
  });
 }

 void NewGame(){CancelSearch();uciMoves.Clear();sanMoves.Clear();gameResult="*";gameStarted=DateTime.Now;UpdateMovePanel();pos=new ChessPosition();seen.Clear();seen[pos.Key()]=1;ended=false;selected=dragging=lastF=lastT=-1;Assess();}
 int Square(Point p){int x=(p.X-Left)/Cell,y=(p.Y-Top)/Cell;if(p.X<Left||p.Y<Top||x<0||x>7||y<0||y>7)return -1;return flipped?(y*8+7-x):((7-y)*8+x);}
 Rectangle Rect(int sq){int x=sq%8,y=7-sq/8;if(flipped){x=7-x;y=7-y;}return new Rectangle(Left+x*Cell,Top+y*Cell,Cell,Cell);}
 void Down(object o,MouseEventArgs e){if(e.Button!=MouseButtons.Left||ended||thinking||pos.Side!=human)return;int sq=Square(e.Location);if(sq<0)return;if(selected>=0&&ChessPosition.Owner(pos.B[sq])!=human){TryMove(selected,sq);return;}if(ChessPosition.Owner(pos.B[sq])==human){selected=dragging=sq;mouse=e.Location;Capture=true;Invalidate();}}
 void Up(object o,MouseEventArgs e){if(dragging<0)return;int from=dragging;dragging=-1;Capture=false;int to=Square(e.Location);if(to>=0&&to!=from)TryMove(from,to);Invalidate();}
 char Promotion(){using(var f=new Form()){f.Text="Promote pawn";f.ClientSize=new Size(290,70);f.StartPosition=FormStartPosition.CenterParent;char answer='Q';for(int i=0;i<4;i++){char piece="QRBN"[i];var b=new Button{Text=piece.ToString(),Left=10+i*70,Top=15,Width=60,DialogResult=DialogResult.OK};b.Click+=delegate{answer=piece;};f.Controls.Add(b);}return f.ShowDialog(this)==DialogResult.OK?answer:'\0';}}
 void TryMove(int from,int to){char promotion='\0';if(char.ToUpperInvariant(pos.B[from])=='P'&&(to/8==0||to/8==7)){if(!pos.Legal(new ChessPosition.Move(from,to,'Q'))){status="Illegal move";Invalidate();return;}promotion=Promotion();if(promotion=='\0')return;}var m=new ChessPosition.Move(from,to,promotion);if(pos.Legal(m))Play(m);else status="Illegal move - choose another destination";Invalidate();}
 void Play(ChessPosition.Move m){sanMoves.Add(ChessPgn.San(pos,m));uciMoves.Add(StockfishUci.MoveText(m));lastF=m.F;lastT=m.T;pos.Apply(m);selected=dragging=-1;string key=pos.Key();if(!seen.ContainsKey(key))seen[key]=0;seen[key]++;Assess();UpdateMovePanel();}
 void Assess(){var moves=pos.Moves();if(moves.Count==0){ended=true;gameResult=pos.Check(pos.Side)?(pos.Side==1?"0-1":"1-0"):"1/2-1/2";status=pos.Check(pos.Side)?"Checkmate - "+(pos.Side==human?"computer wins":"you win"):"Draw - stalemate";return;}if(pos.Halfmove>=100||seen[pos.Key()]>=3){ended=true;gameResult="1/2-1/2";status="Draw - fifty moves or threefold repetition";return;}int material=0;foreach(char c in pos.B)if(c!='.'&&char.ToUpperInvariant(c)!='K')material++;if(material==0){ended=true;gameResult="1/2-1/2";status="Draw - kings only";return;}status=(pos.Side==human?"Your move - drag a piece":"Computer thinking...")+(pos.Check(pos.Side)?" (check)":"");}
 void Pawn(Graphics g,bool white,Rectangle area){float x=area.X+area.Width/2f,y=area.Y,scale=area.Width/64f;var state=g.Save();g.TranslateTransform(x,y);g.ScaleTransform(scale,scale);g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;using(var body=new System.Drawing.Drawing2D.GraphicsPath())using(var fill=new System.Drawing.Drawing2D.LinearGradientBrush(new Point(-18,0),new Point(18,0),white?Color.White:Color.FromArgb(42,42,42),white?Color.FromArgb(225,225,225):Color.Black))using(var edge=new Pen(white?Color.FromArgb(25,25,25):Color.FromArgb(245,245,230),white?1.3f:0.8f)){edge.LineJoin=System.Drawing.Drawing2D.LineJoin.Round;body.StartFigure();body.AddLine(-6,27,6,27);body.AddBezier(6,27,4,34,6,40,10,45);body.AddBezier(10,45,11,47,14,47,14,50);body.AddLine(14,50,14,53);body.AddLine(14,53,-14,53);body.AddLine(-14,53,-14,50);body.AddBezier(-14,50,-14,47,-11,47,-10,45);body.AddBezier(-10,45,-6,40,-4,34,-6,27);body.CloseFigure();g.FillPath(fill,body);g.DrawPath(edge,body);g.FillEllipse(fill,-8,12,16,16);g.DrawEllipse(edge,-8,12,16,16);using(var detail=new Pen(white?Color.FromArgb(110,110,110):Color.FromArgb(125,125,125),0.8f)){g.DrawLine(detail,-11,49,11,49);g.DrawLine(detail,-5,30,5,30);}}g.Restore(state);}
 void SolidPiece(Graphics g,char kind,bool white,Rectangle area){var state=g.Save();g.TranslateTransform(area.X+area.Width/2f,area.Y);g.ScaleTransform(area.Width/64f,area.Width/64f);g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;using(var shape=new System.Drawing.Drawing2D.GraphicsPath())using(var fill=new System.Drawing.Drawing2D.LinearGradientBrush(new Point(-18,0),new Point(18,0),white?Color.White:Color.FromArgb(42,42,42),white?Color.FromArgb(225,225,225):Color.Black))using(var edge=new Pen(white?Color.FromArgb(25,25,25):Color.FromArgb(245,245,230),white?1.3f:0.8f)){edge.LineJoin=System.Drawing.Drawing2D.LineJoin.Round;PointF[] points;
 switch(kind){
 case 'R': points=new PointF[]{new PointF(-15,12),new PointF(-7,12),new PointF(-7,18),new PointF(-3,18),new PointF(-3,12),new PointF(3,12),new PointF(3,18),new PointF(7,18),new PointF(7,12),new PointF(15,12),new PointF(15,25),new PointF(10,29),new PointF(10,44),new PointF(16,49),new PointF(16,54),new PointF(-16,54),new PointF(-16,49),new PointF(-10,44),new PointF(-10,29),new PointF(-15,25)};break;
 case 'N': points=new PointF[]{new PointF(-16,54),new PointF(16,54),new PointF(15,45),new PointF(12,29),new PointF(5,16),new PointF(-1,10),new PointF(-2,17),new PointF(-9,20),new PointF(-18,32),new PointF(-16,37),new PointF(-9,36),new PointF(-4,31),new PointF(-2,38),new PointF(-11,46)};break;
 case 'B': points=new PointF[]{new PointF(0,8),new PointF(10,19),new PointF(12,25),new PointF(8,31),new PointF(4,34),new PointF(7,44),new PointF(16,49),new PointF(16,54),new PointF(-16,54),new PointF(-16,49),new PointF(-7,44),new PointF(-4,34),new PointF(-8,31),new PointF(-12,25),new PointF(-10,19)};break;
 case 'Q': points=new PointF[]{new PointF(-19,15),new PointF(-10,25),new PointF(-9,10),new PointF(-3,24),new PointF(0,7),new PointF(3,24),new PointF(9,10),new PointF(10,25),new PointF(19,15),new PointF(11,35),new PointF(7,44),new PointF(17,49),new PointF(17,54),new PointF(-17,54),new PointF(-17,49),new PointF(-7,44),new PointF(-11,35)};break;
 default: points=new PointF[]{new PointF(-3,7),new PointF(3,7),new PointF(3,12),new PointF(9,12),new PointF(9,17),new PointF(3,17),new PointF(3,22),new PointF(14,22),new PointF(15,28),new PointF(8,35),new PointF(7,44),new PointF(17,49),new PointF(17,54),new PointF(-17,54),new PointF(-17,49),new PointF(-7,44),new PointF(-8,35),new PointF(-15,28),new PointF(-14,22),new PointF(-3,22),new PointF(-3,17),new PointF(-9,17),new PointF(-9,12),new PointF(-3,12)};break;
 }if(kind=='N'){shape.StartFigure();shape.AddLine(-16,54,16,54);shape.AddBezier(16,54,16,33,12,17,-1,10);shape.AddLine(-1,10,-2,17);shape.AddBezier(-2,17,-9,17,-14,26,-18,32);shape.AddLine(-18,32,-16,37);shape.AddLine(-16,37,-9,36);shape.AddLine(-9,36,-4,31);shape.AddBezier(-4,31,2,37,-7,44,-13,48);shape.AddLine(-13,48,-16,54);shape.CloseFigure();}else shape.AddPolygon(points);g.FillPath(fill,shape);g.DrawPath(edge,shape);
 // Small identification marks leave the body predominantly its side's color.
 using(var detail=new Pen(white?Color.FromArgb(55,55,55):Color.FromArgb(205,205,190),1f)){if(kind=='N'){using(var eye=new SolidBrush(detail.Color))g.FillEllipse(eye,-5,22,2.4f,2.4f);}if(kind=='B')g.DrawLine(detail,4,17,-2,25);g.DrawLine(detail,-12,50,12,50);if(kind!='N'){g.DrawLine(detail,-7,44,7,44);if(kind=='R')g.DrawLine(detail,-11,25,11,25);if(kind=='Q'){g.DrawLine(detail,-10,34,10,34);g.DrawLine(detail,-9,37,9,37);}if(kind=='K')g.DrawLine(detail,-9,29,9,29);}else{g.DrawBezier(detail,4,25,10,33,9,41,11,46);g.DrawLine(detail,-15,33,-11,32);}}
 }g.Restore(state);}
 void Piece(Graphics g,char c,Rectangle area){if(c=='.')return;bool white=ChessPosition.Owner(c)==1;if(unicode){char kind=char.ToUpperInvariant(c);if(kind=='P')Pawn(g,white,area);else SolidPiece(g,kind,white,area);return;}string letters="KQRBNPkqrbnp",symbols="\u265a\u265b\u265c\u265d\u265e\u265f\u265a\u265b\u265c\u265d\u265e\u265f";int i=letters.IndexOf(c);string text=unicode&&i>=0?symbols[i].ToString():c.ToString();using(var path=new System.Drawing.Drawing2D.GraphicsPath())using(var format=new StringFormat()){format.Alignment=StringAlignment.Center;format.LineAlignment=StringAlignment.Center;path.AddString(text,pieces.FontFamily,(int)pieces.Style,pieces.Size,area,format);var smoothing=g.SmoothingMode;g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;using(var fill=new SolidBrush(white?Color.White:Color.Black))g.FillPath(fill,path);using(var outline=new Pen(white?Color.FromArgb(35,35,35):Color.FromArgb(245,245,230),white?1.8f:0.8f)){outline.LineJoin=System.Drawing.Drawing2D.LineJoin.Round;g.DrawPath(outline,path);}g.SmoothingMode=smoothing;}}
 protected override void OnPaint(PaintEventArgs e){base.OnPaint(e);Graphics g=e.Graphics;g.DrawString("You: "+(human==1?"White":"Black")+"    "+(useStockfish?"Stockfish":"Basic built-in opponent"),Font,Brushes.Black,Left,15);for(int sq=0;sq<64;sq++){Rectangle a=Rect(sq);using(var b=new SolidBrush((sq%8+sq/8)%2==0?darkSquare:lightSquare))g.FillRectangle(b,a);if(sq==lastF||sq==lastT){using(var p=new Pen(Color.Gold,3))g.DrawRectangle(p,a);}if(sq==selected){using(var p=new Pen(Color.Blue,3))g.DrawRectangle(p,a);}if(sq!=dragging)Piece(g,pos.B[sq],a);}
 for(int x=0;x<8;x++){g.DrawString(((char)('a'+(flipped?7-x:x))).ToString(),Font,Brushes.Black,Left+x*Cell+26,Top+8*Cell+3);g.DrawString((flipped?x+1:8-x).ToString(),Font,Brushes.Black,8,Top+x*Cell+25);}if(dragging>=0)Piece(g,pos.B[dragging],new Rectangle(mouse.X-32,mouse.Y-32,64,64));g.DrawString(status,Font,Brushes.Black,Left,585);g.DrawString("Drag or click source/destination | F: flip | N: new | Esc: exit",Font,Brushes.Black,Left,605);}
 static long Perft(ChessPosition p,int depth){if(depth==0)return 1;long total=0;foreach(var m in p.Moves()){var q=p.Copy();q.Apply(m);total+=Perft(q,depth-1);}return total;}
 static void SelfTest(){ChessPgn.SelfTest();foreach(string text in new string[]{"e2e4","e1g1","e8c8","a7a8q","h2h1n"})if(StockfishUci.MoveText(StockfishUci.ParseMove(text))!=text)throw new Exception("UCI round trip");foreach(string text in new string[]{"0000","(none)","e9e4","e2e4x","e2e4qq"}){bool rejected=false;try{StockfishUci.ParseMove(text);}catch{rejected=true;}if(!rejected)throw new Exception("UCI invalid move accepted");}var p=new ChessPosition();if(Perft(p,1)!=20||Perft(p,2)!=400)throw new Exception("start position perft");int[] f={13,52,14,59},t={21,36,30,31};for(int i=0;i<4;i++){var m=new ChessPosition.Move(f[i],t[i],'\0');if(!p.Legal(m))throw new Exception("mate test move");p.Apply(m);}if(p.Moves().Count!=0||!p.Check(1))throw new Exception("fools mate");p=new ChessPosition();p.B=new string('.',64).ToCharArray();p.B[4]='K';p.B[7]='R';p.B[60]='k';if(!p.Legal(new ChessPosition.Move(4,6,'\0')))throw new Exception("castling");p.B[61]='r';if(p.Legal(new ChessPosition.Move(4,6,'\0')))throw new Exception("castle through attack");p=new ChessPosition();p.B=new string('.',64).ToCharArray();p.B[4]='K';p.B[60]='k';p.B[48]='P';if(p.Legal(new ChessPosition.Move(48,56,'\0'))||!p.Legal(new ChessPosition.Move(48,56,'N')))throw new Exception("promotion");}
 [STAThread] static void Main(string[] args){if(args.Length>1&&args[0]=="--stockfish-selftest"){try{var board=new ChessPosition();var history=new List<string>();for(int i=0;i<8;i++){string text=StockfishUci.Best(Path.GetFullPath(args[1]),string.Join(" ",history.ToArray()),100,10,1,16,System.Threading.CancellationToken.None);var move=StockfishUci.ParseMove(text);if(!board.Legal(move))throw new Exception("Illegal engine move: "+text);board.Apply(move);history.Add(text);}MessageBox.Show("Stockfish integration test passed: eight legal plies.");}catch(Exception ex){MessageBox.Show(ex.Message,"Stockfish test failed");Environment.ExitCode=1;}return;}if(args.Length>0&&args[0]=="--selftest"){SelfTest();return;}Application.EnableVisualStyles();Application.Run(new ChessPlay(args.Length>0&&args[0]=="black"?-1:1,args.Length>1&&args[1]=="stockfish"));}
}
