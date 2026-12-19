using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace NTgCalls.Native;

internal static partial class NativeMethods
{
    [ModuleInitializer]
    internal static void InitResolver()
    {
        NativeLibrary.SetDllImportResolver(typeof(NativeMethods).Assembly, static (name, assembly, path) =>
        {
            if (name != LibraryName) return nint.Zero;

            var fileName = OperatingSystem.IsWindows()
                ? "ntgcalls.dll"
                : OperatingSystem.IsMacOS()
                    ? "libntgcalls.dylib"
                    : "libntgcalls.so";

            var rid = RuntimeInformation.RuntimeIdentifier;
            var baseDir = AppContext.BaseDirectory;
            string[] candidates =
            [
                Path.Combine(baseDir, "runtimes", rid, "native", fileName),
                Path.Combine(baseDir, "runtimes", OperatingSystem.IsWindows() ? "win-x64" : OperatingSystem.IsMacOS() ? "osx-arm64" : "linux-x64", "native", fileName),
                Path.Combine(baseDir, fileName),
            ];

            foreach (var candidate in candidates)
            {
                if (File.Exists(candidate) && NativeLibrary.TryLoad(candidate, out var handle))
                    return handle;
            }

            return nint.Zero;
        });
    }
}
