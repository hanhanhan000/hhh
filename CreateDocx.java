import java.io.*;
import java.nio.file.*;
import java.util.zip.*;

public class CreateDocx {
    public static void main(String[] args) throws Exception {
        String srcDir = args[0];
        String outputFile = args[1];
        File srcDirFile = new File(srcDir);
        
        try (ZipOutputStream zos = new ZipOutputStream(new FileOutputStream(outputFile))) {
            addFilesRecursively(srcDirFile, srcDirFile, zos);
        }
        System.out.println("DOCX created successfully with " + count + " files!");
    }
    
    private static int count = 0;
    
    private static void addFilesRecursively(File baseDir, File dir, ZipOutputStream zos) throws IOException {
        byte[] buffer = new byte[8192];
        for (File file : dir.listFiles()) {
            if (file.isDirectory()) {
                addFilesRecursively(baseDir, file, zos);
            } else if (file.isFile()) {
                String entryName = file.getAbsolutePath().substring(baseDir.getAbsolutePath().length() + 1)
                    .replace("\\", "/");
                ZipEntry entry = new ZipEntry(entryName);
                zos.putNextEntry(entry);
                try (FileInputStream fis = new FileInputStream(file)) {
                    int len;
                    while ((len = fis.read(buffer)) > 0) {
                        zos.write(buffer, 0, len);
                    }
                }
                zos.closeEntry();
                count++;
            }
        }
    }
}