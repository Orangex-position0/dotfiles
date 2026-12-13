using System;
using System.IO;
using System.IO.Pipes;
using System.Text;
using System.Text.RegularExpressions;
public static class FocusCycle {
    public static int Main(string[] args) {
        try {
            string direction = args.Length == 1 ? args[0] : "check";
            string action;
            switch (direction) {
                case "previous": action="focus_prev"; break;
                case "next": action="focus_next"; break;
                case "check": action="query_status"; break;
                default: return 2;
            }
            string scope=Environment.GetEnvironmentVariable("LEOPARDWM_PIPE_SCOPE");
            if(String.IsNullOrEmpty(scope)) scope=Environment.UserDomainName+"\\"+Environment.UserName;
            string segment=Regex.Replace(scope,"[^a-zA-Z0-9_.-]","_").ToLowerInvariant();
            if(segment.Length>64) segment=segment.Substring(0,64);
            segment=segment.Trim('_');
            string name=segment.Length>0 ? "leopardwm_"+segment : "leopardwm";
            using(var pipe=new NamedPipeClientStream(".",name,PipeDirection.InOut,PipeOptions.Asynchronous)) {
                pipe.Connect(1500);
                var utf8=new UTF8Encoding(false);
                using(var writer=new StreamWriter(pipe,utf8,1024,true))
                using(var reader=new StreamReader(pipe,utf8,false,1024,true)) {
                    writer.WriteLine("{\"type\":\""+action+"\"}"); writer.Flush();
                    var response=reader.ReadLineAsync();
                    if(!response.Wait(2500)) return 3;
                    string text=response.Result;
                    if(String.IsNullOrEmpty(text) || Regex.IsMatch(text,"\"status\"\\s*:\\s*\"error\"")) return 4;
                }
            }
            return 0;
        } catch { return 1; }
    }
}
