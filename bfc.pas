program bfc;
{ Brainf**k compiler written in Free Pascal / Lazarus (console app).

  Usage:
    bfc                    compiles the built-in Hello World program
    bfc prog.bf [out]      compiles prog.bf -> out (default: name of prog)

  How it works: BF source -> Pascal source (run-length optimised)
                -> native executable by calling fpc.
}
{$mode objfpc}{$H+}

uses
  SysUtils, Classes;

const
  { Prints "Hello World!" followed by a newline }
  HelloBF =
    '++++++++[>++++[>++>+++>+++>+<<<<-]>+>+>->>+[<]<-]' +
    '>>.>---.+++++++..+++.>>.<-.<.+++.------.--------.>>+.>++.';

var
  Src: string;
  OutName, PasFile, FpcPath: string;

{ ---------- the compiler: BF -> Pascal ---------- }

function BFToPascal(const Code: string): string;
var
  SL: TStringList;
  i, n, depth: Integer;
  c: Char;
  Indent: string;

  procedure Emit(const S: string);
  begin
    SL.Add(Indent + S);
  end;

begin
  SL := TStringList.Create;
  try
    Indent := '';
    SL.Add('program bfout;');
    SL.Add('{$mode objfpc}{$H+}{$R-}{$Q-}');
    SL.Add('var');
    SL.Add('  m: array[0..65535] of Byte;');
    SL.Add('  p: Integer;');
    SL.Add('  ch: Char;');
    SL.Add('begin');
    SL.Add('  FillChar(m, SizeOf(m), 0);');
    SL.Add('  p := 0;');
    Indent := '  ';
    depth := 0;
    i := 1;
    while i <= Length(Code) do
    begin
      c := Code[i];
      case c of
        '>', '<', '+', '-':
          begin
            { collapse runs of the same command }
            n := 1;
            while (i < Length(Code)) and (Code[i + 1] = c) do
            begin
              Inc(n);
              Inc(i);
            end;
            case c of
              '>': Emit(Format('p := (p + %d) and 65535;', [n]));
              '<': Emit(Format('p := (p - %d) and 65535;', [n]));
              '+': Emit(Format('m[p] := (m[p] + %d) and 255;', [n]));
              '-': Emit(Format('m[p] := (m[p] - %d) and 255;', [n]));
            end;
          end;
        '.': Emit('Write(Chr(m[p]));');
        ',': Emit('if Eof then m[p] := 0 else begin Read(ch); m[p] := Ord(ch); end;');
        '[':
          begin
            Emit('while m[p] <> 0 do');
            Emit('begin');
            Indent := Indent + '  ';
            Inc(depth);
          end;
        ']':
          begin
            if depth = 0 then
              raise Exception.CreateFmt('Unmatched '']'' at position %d', [i]);
            Dec(depth);
            Delete(Indent, 1, 2);
            Emit('end;');
          end;
      end; { other characters are comments }
      Inc(i);
    end;
    if depth <> 0 then
      raise Exception.Create('Unmatched ''['' in program');
    SL.Add('end.');
    Result := SL.Text;
  finally
    SL.Free;
  end;
end;

{ ---------- driver ---------- }

function LoadFile(const FileName: string): string;
var
  SL: TStringList;
begin
  SL := TStringList.Create;
  try
    SL.LoadFromFile(FileName);
    Result := SL.Text;
  finally
    SL.Free;
  end;
end;

procedure SaveFile(const FileName, Data: string);
var
  SL: TStringList;
begin
  SL := TStringList.Create;
  try
    SL.Text := Data;
    SL.SaveToFile(FileName);
  finally
    SL.Free;
  end;
end;

begin
  try
    if ParamCount >= 1 then
    begin
      Src := LoadFile(ParamStr(1));
      if ParamCount >= 2 then
        OutName := ParamStr(2)
      else
        OutName := ChangeFileExt(ParamStr(1), '');
    end
    else
    begin
      WriteLn('No input file given - compiling built-in Hello World.');
      Src := HelloBF;
      OutName := 'hello';
    end;

    PasFile := OutName + '_gen.pas';
    SaveFile(PasFile, BFToPascal(Src));
    WriteLn('Generated ', PasFile);

    { invoke the Free Pascal compiler }
    FpcPath := ExeSearch('fpc', GetEnvironmentVariable('PATH'));
    if FpcPath = '' then
    begin
      WriteLn('Could not find fpc in PATH. Compile manually with:');
      WriteLn('  fpc -O2 -o', OutName, ' ', PasFile);
      Halt(1);
    end;

    if ExecuteProcess(FpcPath, ['-O2', '-o' + OutName, PasFile]) = 0 then
      WriteLn('Compiled OK -> ', OutName, ' (run it with ./', OutName, ')')
    else
    begin
      WriteLn('fpc failed. Is fpc in your PATH?');
      Halt(1);
    end;
  except
    on E: Exception do
    begin
      WriteLn('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
