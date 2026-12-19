using NTgCalls;

NTgCallsClient.SetLogCallback(log =>
{
    Console.WriteLine($"[NTG] [{log.Level}] [{log.Source}] {log.File}:{log.Line} {log.Message}");
});

Console.WriteLine($"NTgCalls Version: {NTgCallsClient.Version}");
Console.WriteLine($"Ping: {NTgCallsClient.Ping()}");

var proto = NTgCallsClient.GetProtocol();
Console.WriteLine($"Protocol: min={proto.MinLayer}, max={proto.MaxLayer}, versions={string.Join(", ", proto.LibraryVersions)}");

var devices = NTgCallsClient.GetMediaDevices();
Console.WriteLine($"Media devices: mic={devices.Microphone.Count}, speaker={devices.Speaker.Count}, camera={devices.Camera.Count}, screen={devices.Screen.Count}");

var gpus = NTgCallsClient.GetGpus();
Console.WriteLine($"GPUs: {gpus.Count}");

using var client = new NTgCallsClient();

client.OnConnectionChange((chatId, state) =>
{
    Console.WriteLine($"[{chatId}] Connection state: {state.Kind} -> {state.State}");
});

client.OnStreamEnd((chatId, type, device) =>
{
    Console.WriteLine($"[{chatId}] Stream ended: {type} ({device})");
});

const long demoChatId = -1001234567890;
var offer = client.CreateCall(demoChatId);
Console.WriteLine($"Created call offer ({offer.Length} bytes)");

var state = client.GetState(demoChatId);
Console.WriteLine($"State: muted={state.Muted}, videoPaused={state.VideoPaused}, videoStopped={state.VideoStopped}");

client.Stop(demoChatId);
Console.WriteLine("Stopped call cleanly.");
