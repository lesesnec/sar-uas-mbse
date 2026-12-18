import org.omg.sysml.interactive.SysMLInteractive;
import org.omg.sysml.interactive.SysMLInteractiveResult;

import java.nio.file.Files;
import java.nio.file.Path;

/**
 * Headless SysML v2 validation using the OMG SysML v2 Pilot Implementation.
 * Usage: java -cp <kernel jar>:. Validate <sysml.library dir> <file.sysml>...
 * All files are parsed together so cross-package references resolve.
 * Exits 1 on any syntax or semantic error.
 */
public class Validate {
    public static void main(String[] args) throws Exception {
        SysMLInteractive sysml = SysMLInteractive.getInstance();
        sysml.loadLibrary(args[0]);
        StringBuilder src = new StringBuilder();
        for (int i = 1; i < args.length; i++) {
            src.append(Files.readString(Path.of(args[i]))).append("\n");
        }
        SysMLInteractiveResult result = sysml.process(src.toString());
        System.out.println(result.formatIssues());
        System.out.println(result.hasErrors() ? "SysML v2 validation: ERRORS" : "SysML v2 validation: OK");
        System.exit(result.hasErrors() ? 1 : 0);
    }
}
