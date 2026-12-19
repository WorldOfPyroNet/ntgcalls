using System.Runtime.InteropServices;
using System.Text;

namespace NTgCalls;

internal sealed unsafe partial class ConvArena : IDisposable
{
    private readonly List<nint> _allocations = [];

    public nint Alloc(int size)
    {
        if (size <= 0) return nint.Zero;
        var ptr = Marshal.AllocHGlobal(size);
        NativeMemory.Clear((void*)ptr, (nuint)size);
        _allocations.Add(ptr);
        return ptr;
    }

    public byte* AllocUtf8(string? value)
    {
        if (value is null) return null;
        var byteCount = Encoding.UTF8.GetByteCount(value);
        var ptr = (byte*)Alloc(byteCount + 1);
        fixed (char* chars = value)
        {
            Encoding.UTF8.GetBytes(chars, value.Length, ptr, byteCount);
        }
        ptr[byteCount] = 0;
        return ptr;
    }

    public byte* AllocBytes(ReadOnlySpan<byte> data, out nuint len)
    {
        len = (nuint)data.Length;
        if (data.IsEmpty) return null;
        var ptr = (byte*)Alloc(data.Length);
        data.CopyTo(new Span<byte>(ptr, data.Length));
        return ptr;
    }

    public T* AllocStruct<T>(in T value) where T : unmanaged
    {
        var ptr = (T*)Alloc(sizeof(T));
        *ptr = value;
        return ptr;
    }

    public Native.ntg_bool* AllocScalar(bool value) => AllocStruct<Native.ntg_bool>(value);
    public T* AllocScalar<T>(T value) where T : unmanaged => AllocStruct(value);

    public T* AllocArray<T>(ReadOnlySpan<T> values, out nuint len) where T : unmanaged
    {
        len = (nuint)values.Length;
        if (values.IsEmpty) return null;
        var ptr = (T*)Alloc(values.Length * sizeof(T));
        values.CopyTo(new Span<T>(ptr, values.Length));
        return ptr;
    }

    public byte** AllocVector(IReadOnlyList<string> values, out nuint len)
    {
        len = (nuint)values.Count;
        if (values.Count == 0) return null;
        var ptr = (byte**)Alloc(values.Count * sizeof(byte*));
        for (var i = 0; i < values.Count; i++) ptr[i] = AllocUtf8(values[i]);
        return ptr;
    }

    public Native.ntg_bytes* AllocVector(IReadOnlyList<byte[]> values, out nuint len)
    {
        len = (nuint)values.Count;
        if (values.Count == 0) return null;
        var ptr = (Native.ntg_bytes*)Alloc(values.Count * sizeof(Native.ntg_bytes));
        for (var i = 0; i < values.Count; i++)
        {
            ptr[i] = new Native.ntg_bytes { data = AllocBytes(values[i], out var itemLen), len = itemLen };
        }
        return ptr;
    }

    public long* AllocVector(IReadOnlyList<long> values, out nuint len)
    {
        len = (nuint)values.Count;
        if (values.Count == 0) return null;
        var ptr = (long*)Alloc(values.Count * sizeof(long));
        for (var i = 0; i < values.Count; i++) ptr[i] = values[i];
        return ptr;
    }

    public uint* AllocVector(IReadOnlyList<uint> values, out nuint len)
    {
        len = (nuint)values.Count;
        if (values.Count == 0) return null;
        var ptr = (uint*)Alloc(values.Count * sizeof(uint));
        for (var i = 0; i < values.Count; i++) ptr[i] = values[i];
        return ptr;
    }

    public int* AllocVector(IReadOnlyList<int> values, out nuint len)
    {
        len = (nuint)values.Count;
        if (values.Count == 0) return null;
        var ptr = (int*)Alloc(values.Count * sizeof(int));
        for (var i = 0; i < values.Count; i++) ptr[i] = values[i];
        return ptr;
    }

    public void Dispose()
    {
        for (var i = _allocations.Count - 1; i >= 0; i--)
        {
            Marshal.FreeHGlobal(_allocations[i]);
        }
        _allocations.Clear();
    }
}

internal static unsafe partial class NativeHelpers
{
    public static string ReadUtf8(byte* ptr)
    {
        if (ptr is null) return string.Empty;
        return Marshal.PtrToStringUTF8((nint)ptr) ?? string.Empty;
    }

    public static string? ReadOptionalUtf8(byte* ptr)
    {
        return ptr is null ? null : Marshal.PtrToStringUTF8((nint)ptr);
    }

    public static string TakeString(byte* ptr)
    {
        if (ptr is null) return string.Empty;
        try
        {
            return Marshal.PtrToStringUTF8((nint)ptr) ?? string.Empty;
        }
        finally
        {
            Native.NativeMethods.ntg_string_free(ptr);
        }
    }

    public static byte[] ReadBytes(byte* ptr, nuint len)
    {
        if (ptr is null || len == 0) return [];
        var result = new byte[checked((int)len)];
        new ReadOnlySpan<byte>(ptr, result.Length).CopyTo(result);
        return result;
    }

    public static byte[]? ReadOptionalBytes(byte* ptr, nuint len)
    {
        return ptr is null ? null : ReadBytes(ptr, len);
    }

    public static byte[] TakeBytes(byte* ptr, nuint len)
    {
        if (ptr is null) return [];
        try
        {
            return ReadBytes(ptr, len);
        }
        finally
        {
            Native.NativeMethods.ntg_bytes_free(ptr);
        }
    }

    public static List<string> ReadList(byte** ptr, nuint len)
    {
        var list = new List<string>(checked((int)len));
        if (ptr is null) return list;
        for (nuint i = 0; i < len; i++) list.Add(ReadUtf8(ptr[i]));
        return list;
    }

    public static List<byte[]> ReadList(Native.ntg_bytes* ptr, nuint len)
    {
        var list = new List<byte[]>(checked((int)len));
        if (ptr is null) return list;
        for (nuint i = 0; i < len; i++) list.Add(ReadBytes(ptr[i].data, ptr[i].len));
        return list;
    }

    public static List<long> ReadList(long* ptr, nuint len)
    {
        var list = new List<long>(checked((int)len));
        if (ptr is null) return list;
        for (nuint i = 0; i < len; i++) list.Add(ptr[i]);
        return list;
    }

    public static List<uint> ReadList(uint* ptr, nuint len)
    {
        var list = new List<uint>(checked((int)len));
        if (ptr is null) return list;
        for (nuint i = 0; i < len; i++) list.Add(ptr[i]);
        return list;
    }

    public static List<int> ReadList(int* ptr, nuint len)
    {
        var list = new List<int>(checked((int)len));
        if (ptr is null) return list;
        for (nuint i = 0; i < len; i++) list.Add(ptr[i]);
        return list;
    }

    public static byte** AsOut(byte** p) => p;
    public static Native.ntg_bool* AsOut(bool* p) => (Native.ntg_bool*)p;
    public static T* AsOut<T>(T* p) where T : unmanaged => p;
}

public enum VideoRotation : int
{
    Deg0 = 0,
    Deg90 = 90,
    Deg180 = 180,
    Deg270 = 270,
}

internal static class VideoRotationNativeExtensions
{
    public static Native.ntg_video_rotation ToNative(this VideoRotation value) => (Native.ntg_video_rotation)value;
    public static VideoRotation ToManaged(this Native.ntg_video_rotation value) => (VideoRotation)value;
}
