@typemap Vector<bytes> = ntg_bytes
@typemap Vector<*> = *
@typemap long = long
@typemap ulong = ulong
@typemap int = int
@typemap uint = uint
@typemap int8 = sbyte
@typemap uint8 = byte
@typemap int16 = short
@typemap uint16 = ushort
@typemap bool = ntg_bool
@typemap double = double
@typemap string = byte*
@typemap bytes = byte
@typemap Void = void
@typemap media.* = ntg_*
@typemap models.* = ntg_*
@typemap p2p.* = ntg_*
@typemap e2e.* = ntg_*
@typemap instances.* = ntg_*
@typemap * = ntg_*
@config reserve_prefix = @
@config reserved = abstract as base bool break byte case catch char checked class const continue decimal default delegate do double else enum event explicit extern false finally fixed float for foreach goto if implicit in int interface internal is lock long namespace new null object operator out override params private protected public readonly ref return sbyte sealed short sizeof stackalloc static string struct switch this throw true try typeof uint ulong unchecked unsafe ushort using virtual void volatile while
@out @{config.self_dir}/NativeMethods.g.cs
@{config.banner}
using System.Runtime.InteropServices;

namespace NTgCalls.Native;

[StructLayout(LayoutKind.Sequential, Size = 1)]
internal readonly struct ntg_bool(byte value)
{
    public readonly byte Value = value;
    public static implicit operator ntg_bool(bool v) => new(v ? (byte)1 : (byte)0);
    public static implicit operator bool(ntg_bool v) => v.Value != 0;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct ntg_bytes
{
    public byte* data;
    public nuint len;
}

internal enum ntg_result : int
{
    NTG_OK = 0,
    NTG_ERR_UNKNOWN = -1,
    NTG_ERR_NULL_POINTER = -2,
@for e in excs
    NTG_ERR_@{e.name|snake|upper} = @{e.code},
@end
}

internal enum ntg_log_level : int
{
    NTG_LOG_DEBUG = 1,
    NTG_LOG_INFO = 2,
    NTG_LOG_WARNING = 4,
    NTG_LOG_ERROR = 8,
}

internal enum ntg_log_source : int
{
    NTG_LOG_SOURCE_WEBRTC = 1,
    NTG_LOG_SOURCE_SELF = 2,
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct ntg_log_message
{
    public ntg_log_level level;
    public ntg_log_source source;
    public byte* file;
    public uint line;
    public byte* message;
}

[UnmanagedFunctionPointer(CallingConvention.Cdecl)]
internal unsafe delegate void ntg_log_cb(ntg_log_message message, void* user_data);

@for e in enums
@if e.emit
internal enum ntg_@{e.name|snake} : int
{
@for mem in e.members
    NTG_@{e.name|snake|upper}_@{mem.disp|snake|upper},
@end
}

@end
@end
@for s in structs
[StructLayout(LayoutKind.Sequential)]
internal unsafe struct ntg_@{s.name|snake}
{
@for f in s.fields
@if f.bytes
    public byte* @{f.name|snake|reserve};
    public nuint @{f.name|snake|reserve}_len;
@else
@if f.string
    public byte* @{f.name|snake|reserve};
@else
@if f.vector
    public @{f.type|type|snake}* @{f.name|snake|reserve};
    public nuint @{f.name|snake|reserve}_len;
@else
@if f.optional
    public @{f.type|type|snake}* @{f.name|snake|reserve};
@else
    public @{f.type|type|snake} @{f.name|snake|reserve};
@end
@end
@end
@end
@end
}

@end
@for u in unions
internal enum ntg_@{u.name|snake}_kind : int
{
@for a in u.alts
    NTG_@{u.name|snake|upper}_@{a.tag|snake|upper},
@end
}

[StructLayout(LayoutKind.Explicit)]
internal unsafe struct ntg_@{u.name|snake}_data
{
@for a in u.alts
    [FieldOffset(0)]
    public ntg_@{a.name|snake} @{a.tag|snake|reserve};
@end
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct ntg_@{u.name|snake}
{
    public ntg_@{u.name|snake}_kind kind;
    public ntg_@{u.name|snake}_data data;
}

@end
@for me in mapentries
[StructLayout(LayoutKind.Sequential)]
internal unsafe struct @{me.valtl|type|snake}_entry
{
    public @{me.keytl|type|snake} key;
    public @{me.valtl|type|snake} value;
}

@end
@for cb in callbacks
[UnmanagedFunctionPointer(CallingConvention.Cdecl)]
internal unsafe delegate void ntg_@{cb.name|snake}_cb(
    nint handle,
@for a in cb.cbargs
@if a.bytes
    byte* @{a.name|snake|reserve}, nuint @{a.name|snake|reserve}_len,
@else
@if a.string
    byte* @{a.name|snake|reserve},
@else
@if a.vector
    @{a.type|type|snake}* @{a.name|snake|reserve}, nuint @{a.name|snake|reserve}_len,
@else
    @{a.type|type|snake} @{a.name|snake|reserve},
@end
@end
@end
@end
    void* user_data
);

@end
internal static unsafe partial class NativeMethods
{
    private const string LibraryName = "ntgcalls";

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern byte* ntg_get_version();

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern byte* ntg_last_error();

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern void ntg_set_log_callback(ntg_log_cb? callback, void* user_data);

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern nint ntg_instance_create();

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern void ntg_instance_destroy(nint handle);

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern void ntg_string_free(byte* value);

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern void ntg_bytes_free(void* value);

@for s in structs
    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern void ntg_@{s.name|snake}_free(ntg_@{s.name|snake}* value);

@end
@for u in unions
    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern void ntg_@{u.name|snake}_free(ntg_@{u.name|snake}* value);

@end
@for me in mapentries
    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern void @{me.valtl|type|snake}_entry_free(@{me.valtl|type|snake}_entry* entries, nuint len);

@end
@for c in classes
@for m in c.methods
@if m.iscb
@else
    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern ntg_result ntg_@{m.name|snake}(
@if m.static
@else
@if m.isvoid
@if m.params
        nint handle,
@else
        nint handle
@end
@else
        nint handle,
@end
@end
@if m.isvoid
@for p in m.params
@if p.bytes
        byte* @{p.name|snake|reserve}, nuint @{p.name|snake|reserve}_len@{p.sep}
@else
@if p.string
        byte* @{p.name|snake|reserve}@{p.sep}
@else
@if p.vector
        @{p.type|type|snake}* @{p.name|snake|reserve}, nuint @{p.name|snake|reserve}_len@{p.sep}
@else
@if p.optional
        @{p.type|type|snake}* @{p.name|snake|reserve}@{p.sep}
@else
        @{p.type|type|snake} @{p.name|snake|reserve}@{p.sep}
@end
@end
@end
@end
@end
@else
@for p in m.params
@if p.bytes
        byte* @{p.name|snake|reserve}, nuint @{p.name|snake|reserve}_len,
@else
@if p.string
        byte* @{p.name|snake|reserve},
@else
@if p.vector
        @{p.type|type|snake}* @{p.name|snake|reserve}, nuint @{p.name|snake|reserve}_len,
@else
@if p.optional
        @{p.type|type|snake}* @{p.name|snake|reserve},
@else
        @{p.type|type|snake} @{p.name|snake|reserve},
@end
@end
@end
@end
@end
@if m.retstring
        byte** @out
@else
@if m.retbytes
        byte** @out, nuint* out_len
@else
@if m.retvector
        @{m.ret|type|snake}** @out, nuint* out_len
@else
@if m.retmap
        @{m.retmapval|type|snake}_entry** @out, nuint* out_len
@else
        @{m.ret|type|snake}* @out
@end
@end
@end
@end
@end
    );

@end
@end
@end
@for cb in callbacks
    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern ntg_result ntg_on_@{cb.name|snake}(nint handle, ntg_@{cb.name|snake}_cb? callback, void* user_data);

@end
}
