@typemap Vector<*> = *
@typemap long = long
@typemap ulong = ulong
@typemap int = int
@typemap uint = uint
@typemap int8 = sbyte
@typemap uint8 = byte
@typemap int16 = short
@typemap uint16 = ushort
@typemap bool = bool
@typemap double = double
@typemap string = string
@typemap bytes = byte[]
@typemap media.* = *
@typemap models.* = *
@typemap p2p.* = *
@typemap e2e.* = *
@typemap instances.* = *
@typemap * = *
@config reserve_prefix = @
@config reserved = abstract as base bool break byte case catch char checked class const continue decimal default delegate do double else enum event explicit extern false finally fixed float for foreach goto if implicit in int interface internal is lock long namespace new null object operator out override params private protected public readonly ref return sbyte sealed short sizeof stackalloc static string struct switch this throw true try typeof uint ulong unchecked unsafe ushort using virtual void volatile while
@file @{config.self_dir}/Enums.g.cs
@{config.banner}
using NTgCalls.Native;

namespace NTgCalls;

@for e in enums
@if e.emit
public enum @{e.name}
{
@for mem in e.members
    @{mem.disp|pascal},
@end
}

internal static class @{e.name}NativeExtensions
{
    public static ntg_@{e.name|snake} ToNative(this @{e.name} value) => value switch
    {
@for mem in e.members
        @{e.name}.@{mem.disp|pascal} => ntg_@{e.name|snake}.NTG_@{e.name|snake|upper}_@{mem.disp|snake|upper},
@end
        _ => throw new ArgumentOutOfRangeException(nameof(value), value, null),
    };

    public static @{e.name} ToManaged(this ntg_@{e.name|snake} value) => value switch
    {
@for mem in e.members
        ntg_@{e.name|snake}.NTG_@{e.name|snake|upper}_@{mem.disp|snake|upper} => @{e.name}.@{mem.disp|pascal},
@end
        _ => throw new ArgumentOutOfRangeException(nameof(value), value, null),
    };
}

@end
@end
@endfile
@file @{config.self_dir}/Exceptions.g.cs
@{config.banner}
using NTgCalls.Native;

namespace NTgCalls;

public enum NTgCallsErrorKind
{
@for e in excs
    @{e.name|pascal},
@end
    Unknown,
}

public class NTgCallsException : Exception
{
    public NTgCallsErrorKind Kind { get; }
    public int ErrorCode { get; }

    public NTgCallsException(NTgCallsErrorKind kind, int errorCode, string message)
        : base(string.IsNullOrEmpty(message) ? kind.ToString() : $"{kind}: {message}")
    {
        Kind = kind;
        ErrorCode = errorCode;
    }
}

@for e in excs
public sealed class @{e.name|pascal}Exception : NTgCallsException
{
    public @{e.name|pascal}Exception(string message)
        : base(NTgCallsErrorKind.@{e.name|pascal}, (int)ntg_result.NTG_ERR_@{e.name|snake|upper}, message)
    {
    }
}

@end
internal static unsafe class NativeCheck
{
    public static void ThrowIfError(ntg_result code)
    {
        if (code == ntg_result.NTG_OK) return;
        var message = NativeHelpers.ReadUtf8(NativeMethods.ntg_last_error());
        throw code switch
        {
@for e in excs
            ntg_result.NTG_ERR_@{e.name|snake|upper} => new @{e.name|pascal}Exception(message),
@end
            _ => new NTgCallsException(NTgCallsErrorKind.Unknown, (int)code, message),
        };
    }
}
@endfile
@file @{config.self_dir}/Structs.g.cs
@{config.banner}
using NTgCalls.Native;

namespace NTgCalls;

@for s in structs
public sealed partial class @{s.name}
{
@for f in s.fields
@if f.bytes
@if f.optional
    public byte[]? @{f.name|pascal} { get; set; }
@else
    public byte[] @{f.name|pascal} { get; set; } = [];
@end
@else
@if f.string
@if f.optional
    public string? @{f.name|pascal} { get; set; }
@else
    public string @{f.name|pascal} { get; set; } = string.Empty;
@end
@else
@if f.vector
@if f.optional
    public List<@{f.type|type}>? @{f.name|pascal} { get; set; }
@else
    public List<@{f.type|type}> @{f.name|pascal} { get; set; } = [];
@end
@else
@if f.optional
@if f.scalar
    public @{f.type|type}? @{f.name|pascal} { get; set; }
@else
@if f.isstruct
    public @{f.type|type}? @{f.name|pascal} { get; set; }
@else
    public @{f.type|type}? @{f.name|pascal} { get; set; }
@end
@end
@else
@if f.isstruct
    public @{f.type|type} @{f.name|pascal} { get; set; } = new();
@else
    public @{f.type|type} @{f.name|pascal} { get; set; }
@end
@end
@end
@end
@end
@end

    internal unsafe ntg_@{s.name|snake} ToNative(ConvArena arena)
    {
        var native = default(ntg_@{s.name|snake});
@for f in s.fields
@if f.bytes
@if f.optional
        if (@{f.name|pascal} is not null)
        {
            native.@{f.name|snake|reserve} = arena.AllocBytes(@{f.name|pascal}, out var @{f.name|snake|reserve}_len);
            native.@{f.name|snake|reserve}_len = @{f.name|snake|reserve}_len;
        }
@else
        native.@{f.name|snake|reserve} = arena.AllocBytes(@{f.name|pascal}, out var @{f.name|snake|reserve}_len);
        native.@{f.name|snake|reserve}_len = @{f.name|snake|reserve}_len;
@end
@else
@if f.string
        native.@{f.name|snake|reserve} = arena.AllocUtf8(@{f.name|pascal});
@else
@if f.vector
@if f.optional
        if (@{f.name|pascal} is not null)
        {
            native.@{f.name|snake|reserve} = arena.AllocVector(@{f.name|pascal}, out var @{f.name|snake|reserve}_len);
            native.@{f.name|snake|reserve}_len = @{f.name|snake|reserve}_len;
        }
@else
        native.@{f.name|snake|reserve} = arena.AllocVector(@{f.name|pascal}, out var @{f.name|snake|reserve}_len);
        native.@{f.name|snake|reserve}_len = @{f.name|snake|reserve}_len;
@end
@else
@if f.optional
        if (@{f.name|pascal} is not null)
        {
@if f.scalar
            native.@{f.name|snake|reserve} = arena.AllocScalar(@{f.name|pascal}.Value);
@else
@if f.isstruct
            native.@{f.name|snake|reserve} = arena.AllocStruct(@{f.name|pascal}.ToNative(arena));
@else
            native.@{f.name|snake|reserve} = arena.AllocStruct(@{f.name|pascal}.Value.ToNative());
@end
@end
        }
@else
@if f.scalar
        native.@{f.name|snake|reserve} = @{f.name|pascal};
@else
@if f.isstruct
        native.@{f.name|snake|reserve} = @{f.name|pascal}.ToNative(arena);
@else
        native.@{f.name|snake|reserve} = @{f.name|pascal}.ToNative();
@end
@end
@end
@end
@end
@end
@end
        return native;
    }

    internal static unsafe @{s.name} FromNative(in ntg_@{s.name|snake} native)
    {
        var managed = new @{s.name}();
@for f in s.fields
@if f.bytes
@if f.optional
        managed.@{f.name|pascal} = NativeHelpers.ReadOptionalBytes(native.@{f.name|snake|reserve}, native.@{f.name|snake|reserve}_len);
@else
        managed.@{f.name|pascal} = NativeHelpers.ReadBytes(native.@{f.name|snake|reserve}, native.@{f.name|snake|reserve}_len);
@end
@else
@if f.string
@if f.optional
        managed.@{f.name|pascal} = NativeHelpers.ReadOptionalUtf8(native.@{f.name|snake|reserve});
@else
        managed.@{f.name|pascal} = NativeHelpers.ReadUtf8(native.@{f.name|snake|reserve});
@end
@else
@if f.vector
@if f.optional
        if (native.@{f.name|snake|reserve} is not null)
        {
            managed.@{f.name|pascal} = NativeHelpers.ReadList(native.@{f.name|snake|reserve}, native.@{f.name|snake|reserve}_len);
        }
@else
        managed.@{f.name|pascal} = NativeHelpers.ReadList(native.@{f.name|snake|reserve}, native.@{f.name|snake|reserve}_len);
@end
@else
@if f.optional
        if (native.@{f.name|snake|reserve} is not null)
        {
@if f.scalar
            managed.@{f.name|pascal} = *native.@{f.name|snake|reserve};
@else
@if f.isstruct
            managed.@{f.name|pascal} = @{f.type|type}.FromNative(in *native.@{f.name|snake|reserve});
@else
            managed.@{f.name|pascal} = (*native.@{f.name|snake|reserve}).ToManaged();
@end
@end
        }
@else
@if f.scalar
        managed.@{f.name|pascal} = native.@{f.name|snake|reserve};
@else
@if f.isstruct
        managed.@{f.name|pascal} = @{f.type|type}.FromNative(in native.@{f.name|snake|reserve});
@else
        managed.@{f.name|pascal} = native.@{f.name|snake|reserve}.ToManaged();
@end
@end
@end
@end
@end
@end
@end
        return managed;
    }
}

internal sealed unsafe partial class ConvArena
{
    public ntg_@{s.name|snake}* AllocVector(IReadOnlyList<@{s.name}> values, out nuint len)
    {
        len = (nuint)values.Count;
        if (values.Count == 0) return null;
        var ptr = (ntg_@{s.name|snake}*)Alloc(values.Count * sizeof(ntg_@{s.name|snake}));
        for (var i = 0; i < values.Count; i++) ptr[i] = values[i].ToNative(this);
        return ptr;
    }
}

internal static unsafe partial class NativeHelpers
{
    public static List<@{s.name}> ReadList(ntg_@{s.name|snake}* ptr, nuint len)
    {
        var list = new List<@{s.name}>(checked((int)len));
        if (ptr is null) return list;
        for (nuint i = 0; i < len; i++) list.Add(@{s.name}.FromNative(in ptr[i]));
        return list;
    }
}

internal static class @{s.name}NativeExtensions
{
    public static @{s.name} ToManaged(this ntg_@{s.name|snake} native) => @{s.name}.FromNative(in native);
}

@end
@for u in unions
public abstract record @{u.name}
{
@for a in u.alts
    public sealed record @{a.tag|pascal}(@{a.name} Value) : @{u.name};
@end

    internal unsafe ntg_@{u.name|snake} ToNative(ConvArena arena) => this switch
    {
@for a in u.alts
        @{a.tag|pascal} v => new ntg_@{u.name|snake}
        {
            kind = ntg_@{u.name|snake}_kind.NTG_@{u.name|snake|upper}_@{a.tag|snake|upper},
            data = new ntg_@{u.name|snake}_data { @{a.tag|snake|reserve} = v.Value.ToNative(arena) },
        },
@end
        _ => throw new InvalidOperationException($"Unsupported @{u.name} variant: {GetType().Name}"),
    };

    internal static unsafe @{u.name} FromNative(in ntg_@{u.name|snake} native) => native.kind switch
    {
@for a in u.alts
        ntg_@{u.name|snake}_kind.NTG_@{u.name|snake|upper}_@{a.tag|snake|upper} => new @{a.tag|pascal}(@{a.name}.FromNative(in native.data.@{a.tag|snake|reserve})),
@end
        _ => throw new ArgumentOutOfRangeException(nameof(native.kind), native.kind, null),
    };
}

@end
@endfile
@file @{config.self_dir}/Client.g.cs
@{config.banner}
using NTgCalls.Native;

namespace NTgCalls;

public enum LogLevel
{
    Debug = 1,
    Info = 2,
    Warning = 4,
    Error = 8,
}

public enum LogSource
{
    WebRtc = 1,
    Self = 2,
}

public sealed record LogMessage(LogLevel Level, LogSource Source, string File, uint Line, string Message);

public sealed unsafe class NTgCallsClient : IDisposable
{
    private nint _handle;
    private bool _disposed;
    private static ntg_log_cb? _logCallback;
@for cb in callbacks
    private ntg_@{cb.name|snake}_cb? _@{cb.method|camel}Cb;
@end

    public NTgCallsClient()
    {
        _handle = NativeMethods.ntg_instance_create();
        if (_handle == nint.Zero)
        {
            throw new OutOfMemoryException("Failed to create NTgCalls native instance.");
        }
    }

    public static string Version => NativeHelpers.ReadUtf8(NativeMethods.ntg_get_version());

    public static void SetLogCallback(Action<LogMessage>? callback)
    {
        if (callback is null)
        {
            _logCallback = null;
            NativeMethods.ntg_set_log_callback(null, null);
            return;
        }
        _logCallback = (msg, _) =>
        {
            callback(new LogMessage(
                (LogLevel)msg.level,
                (LogSource)msg.source,
                NativeHelpers.ReadUtf8(msg.file),
                msg.line,
                NativeHelpers.ReadUtf8(msg.message)));
        };
        NativeMethods.ntg_set_log_callback(_logCallback, null);
    }

@for c in classes
@for m in c.methods
@if m.iscb
@else
@if m.static
@if m.isvoid
    public static void @{m.name|pascal}(
@else
@if m.retmap
    public static Dictionary<@{m.retmapkey|type}, @{m.retmapval|type}> @{m.name|pascal}(
@else
@if m.retvector
    public static List<@{m.ret|type}> @{m.name|pascal}(
@else
    public static @{m.ret|type} @{m.name|pascal}(
@end
@end
@end
@else
@if m.isvoid
    public void @{m.name|pascal}(
@else
@if m.retmap
    public Dictionary<@{m.retmapkey|type}, @{m.retmapval|type}> @{m.name|pascal}(
@else
@if m.retvector
    public List<@{m.ret|type}> @{m.name|pascal}(
@else
    public @{m.ret|type} @{m.name|pascal}(
@end
@end
@end
@end
@for p in m.params
@if p.vector
@if p.optional
        IReadOnlyList<@{p.type|type}>? @{p.name|camel|reserve} = null@{p.sep}
@else
        IReadOnlyList<@{p.type|type}> @{p.name|camel|reserve}@{p.sep}
@end
@else
@if p.optional
        @{p.type|type}? @{p.name|camel|reserve} = null@{p.sep}
@else
        @{p.type|type} @{p.name|camel|reserve}@{p.sep}
@end
@end
@end
    )
    {
@if m.static
@else
        ObjectDisposedException.ThrowIf(_disposed, this);
@end
        using var arena = new ConvArena();
@for p in m.params
@if p.string
        var @{p.name|camel|reserve}_c = arena.AllocUtf8(@{p.name|camel|reserve});
@else
@if p.bytes
@if p.optional
        nuint @{p.name|camel|reserve}_len = 0;
        byte* @{p.name|camel|reserve}_c = @{p.name|camel|reserve} is not null ? arena.AllocBytes(@{p.name|camel|reserve}, out @{p.name|camel|reserve}_len) : null;
@else
        byte* @{p.name|camel|reserve}_c = arena.AllocBytes(@{p.name|camel|reserve}, out var @{p.name|camel|reserve}_len);
@end
@else
@if p.vector
@if p.optional
        nuint @{p.name|camel|reserve}_len = 0;
        var @{p.name|camel|reserve}_c = @{p.name|camel|reserve} is not null ? arena.AllocVector(@{p.name|camel|reserve}, out @{p.name|camel|reserve}_len) : null;
@else
        var @{p.name|camel|reserve}_c = arena.AllocVector(@{p.name|camel|reserve}, out var @{p.name|camel|reserve}_len);
@end
@else
@if p.isstruct
@if p.optional
        ntg_@{p.type|type|snake}* @{p.name|camel|reserve}_c = @{p.name|camel|reserve} is not null ? arena.AllocStruct(@{p.name|camel|reserve}.ToNative(arena)) : null;
@else
        var @{p.name|camel|reserve}_c = @{p.name|camel|reserve}.ToNative(arena);
@end
@else
@if p.optional
@if p.scalar
        var @{p.name|camel|reserve}_c = @{p.name|camel|reserve} is not null ? arena.AllocScalar(@{p.name|camel|reserve}.Value) : null;
@else
        ntg_@{p.type|type|snake}* @{p.name|camel|reserve}_c = @{p.name|camel|reserve} is not null ? arena.AllocStruct(@{p.name|camel|reserve}.Value.ToNative()) : null;
@end
@else
@if p.scalar
        var @{p.name|camel|reserve}_c = @{p.name|camel|reserve};
@else
        var @{p.name|camel|reserve}_c = @{p.name|camel|reserve}.ToNative();
@end
@end
@end
@end
@end
@end
@end
@if m.isvoid
@else
@if m.retstring
        byte* @out = null;
@else
@if m.retbytes
        byte* @out = null;
        nuint out_len = 0;
@else
@if m.retvector
@if m.retelscalar
        @{m.ret|type}* @out = null;
@else
        ntg_@{m.ret|type|snake}* @out = null;
@end
        nuint out_len = 0;
@else
@if m.retmap
        ntg_@{m.retmapval|type|snake}_entry* @out = null;
        nuint out_len = 0;
@else
@if m.retscalar
        @{m.ret|type} @out = default;
@else
        ntg_@{m.ret|type|snake} @out = default;
@end
@end
@end
@end
@end
@end
        NativeCheck.ThrowIfError(NativeMethods.ntg_@{m.name|snake}(
@if m.static
@else
@if m.isvoid
@if m.params
            _handle,
@else
            _handle
@end
@else
            _handle,
@end
@end
@if m.isvoid
@for p in m.params
@if p.bytes
            @{p.name|camel|reserve}_c, @{p.name|camel|reserve}_len@{p.sep}
@else
@if p.vector
            @{p.name|camel|reserve}_c, @{p.name|camel|reserve}_len@{p.sep}
@else
            @{p.name|camel|reserve}_c@{p.sep}
@end
@end
@end
@else
@for p in m.params
@if p.bytes
            @{p.name|camel|reserve}_c, @{p.name|camel|reserve}_len,
@else
@if p.vector
            @{p.name|camel|reserve}_c, @{p.name|camel|reserve}_len,
@else
            @{p.name|camel|reserve}_c,
@end
@end
@end
@if m.retseq
            &@out, &out_len
@else
            NativeHelpers.AsOut(&@out)
@end
@end
        ));
@if m.isvoid
@else
@if m.retstring
        return NativeHelpers.TakeString(@out);
@else
@if m.retbytes
        return NativeHelpers.TakeBytes(@out, out_len);
@else
@if m.retvector
        var result = NativeHelpers.ReadList(@out, out_len);
        if (@out is not null)
        {
            NativeMethods.ntg_bytes_free(@out);
        }
        return result;
@else
@if m.retmap
        var result = new Dictionary<@{m.retmapkey|type}, @{m.retmapval|type}>();
        if (@out is not null)
        {
            for (nuint i = 0; i < out_len; i++)
            {
@if m.retmapvalscalar
                result[@out[i].key] = @out[i].value;
@else
@if m.retmapvalstruct
                result[@out[i].key] = @{m.retmapval|type}.FromNative(in @out[i].value);
@else
                result[@out[i].key] = @out[i].value.ToManaged();
@end
@end
            }
            NativeMethods.ntg_@{m.retmapval|type|snake}_entry_free(@out, out_len);
        }
        return result;
@else
@if m.retscalar
        return @out;
@else
@if m.retstruct
        try
        {
            return @{m.ret|type}.FromNative(in @out);
        }
        finally
        {
            NativeMethods.ntg_@{m.ret|type|snake}_free(&@out);
        }
@else
        return @out.ToManaged();
@end
@end
@end
@end
@end
@end
@end
    }

@end
@end
@end
@for cb in callbacks
    public void @{cb.method|pascal}(Action<
@for a in cb.cbargs
@if a.vector
        List<@{a.type|type}>@{a.sep}
@else
        @{a.type|type}@{a.sep}
@end
@end
    >? callback)
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        if (callback is null)
        {
            _@{cb.method|camel}Cb = null;
            NativeCheck.ThrowIfError(NativeMethods.ntg_on_@{cb.name|snake}(_handle, null, null));
            return;
        }
        _@{cb.method|camel}Cb = (_,
@for a in cb.cbargs
@if a.bytes
            @{a.name|camel|reserve}_raw, @{a.name|camel|reserve}_len,
@else
@if a.string
            @{a.name|camel|reserve}_raw,
@else
@if a.vector
            @{a.name|camel|reserve}_raw, @{a.name|camel|reserve}_len,
@else
            @{a.name|camel|reserve}_raw,
@end
@end
@end
@end
            _) =>
        {
@for a in cb.cbargs
@if a.bytes
            var @{a.name|camel|reserve} = NativeHelpers.ReadBytes(@{a.name|camel|reserve}_raw, @{a.name|camel|reserve}_len);
@else
@if a.string
            var @{a.name|camel|reserve} = NativeHelpers.ReadUtf8(@{a.name|camel|reserve}_raw);
@else
@if a.vector
            var @{a.name|camel|reserve} = NativeHelpers.ReadList(@{a.name|camel|reserve}_raw, @{a.name|camel|reserve}_len);
@else
@if a.isstruct
            var @{a.name|camel|reserve} = @{a.type|type}.FromNative(in @{a.name|camel|reserve}_raw);
@else
@if a.scalar
            @{a.type|type} @{a.name|camel|reserve} = @{a.name|camel|reserve}_raw;
@else
            var @{a.name|camel|reserve} = @{a.name|camel|reserve}_raw.ToManaged();
@end
@end
@end
@end
@end
@end
            callback(
@for a in cb.cbargs
                @{a.name|camel|reserve}@{a.sep}
@end
            );
        };
        NativeCheck.ThrowIfError(NativeMethods.ntg_on_@{cb.name|snake}(_handle, _@{cb.method|camel}Cb, null));
    }

@end
    public void Dispose()
    {
        if (_disposed) return;
        _disposed = true;
        if (_handle != nint.Zero)
        {
            NativeMethods.ntg_instance_destroy(_handle);
            _handle = nint.Zero;
        }
        GC.SuppressFinalize(this);
    }

    ~NTgCallsClient()
    {
        Dispose();
    }
}
@endfile
