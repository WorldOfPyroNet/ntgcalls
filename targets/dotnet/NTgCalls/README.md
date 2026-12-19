# NTgCalls for .NET

.NET 8 (C#) bindings for [NTgCalls](https://github.com/pytgcalls/ntgcalls) — a lightweight native WebRTC engine for Telegram group and P2P calls.

## Installation

```bash
dotnet add package NTgCalls
```

## Quick Start

```csharp
using NTgCalls;

NTgCallsClient.SetLogCallback(log =>
    Console.WriteLine($"[{log.Level}] {log.Message}"));

using var client = new NTgCallsClient();
var offerJson = client.CreateCall(-1001234567890);
```

Pair with [PyroNet](https://www.nuget.org/packages/PyroNet) for Telegram MTProto signaling.
