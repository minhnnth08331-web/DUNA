package com.duna.common.util;

import jakarta.servlet.ServletContext;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.util.UUID;

/**
 * Tien ich chuan hoa va luu tep tin khi tai anh san pham / avatar / outfit / danh gia.
 */
public final class FileUploadUtil {

    private FileUploadUtil() {
    }

    public static String safeUploadPath(String folder, String originalName) {
        String cleanName = (originalName == null || originalName.trim().isEmpty())
                ? "image.jpg"
                : originalName.trim().replaceAll("[^A-Za-z0-9._-]", "_");
        return "/uploads/" + folder + "/" + UUID.randomUUID().toString().substring(0, 8) + "_" + cleanName;
    }

    /**
     * Luu file upload tu multipart Part vao thu muc /uploads/<folder>/ trong webapp.
     * Tra ve duong dan tuong doi (/uploads/...) hoac null neu khong co file hop le.
     */
    public static String saveUploadedFile(HttpServletRequest req, String partName, String folder) {
        if (req == null || partName == null) {
            return null;
        }
        String ct = req.getContentType();
        if (ct == null || !ct.toLowerCase().startsWith("multipart/")) {
            return null;
        }
        try {
            Part part = req.getPart(partName);
            if (part == null || part.getSize() <= 0) {
                return null;
            }
            String submitted = extractFileName(part);
            String relPath = safeUploadPath(folder, submitted);
            ServletContext ctx = req.getServletContext();
            String realBase = ctx != null ? ctx.getRealPath("") : null;
            if (realBase != null) {
                File target = new File(realBase, relPath.substring(1).replace('/', File.separatorChar));
                File parent = target.getParentFile();
                if (parent != null && !parent.exists()) {
                    parent.mkdirs();
                }
                try (InputStream in = part.getInputStream(); FileOutputStream out = new FileOutputStream(target)) {
                    byte[] buf = new byte[8192];
                    int len;
                    while ((len = in.read(buf)) != -1) {
                        out.write(buf, 0, len);
                    }
                }
            }
            return relPath;
        } catch (Exception e) {
            return null;
        }
    }

    private static String extractFileName(Part part) {
        String header = part.getHeader("content-disposition");
        if (header == null) {
            return "upload.jpg";
        }
        for (String token : header.split(";")) {
            String trimmed = token.trim();
            if (trimmed.startsWith("filename=")) {
                String name = trimmed.substring(9).trim().replace("\"", "");
                int slash = Math.max(name.lastIndexOf('/'), name.lastIndexOf('\\'));
                return slash >= 0 ? name.substring(slash + 1) : name;
            }
        }
        return "upload.jpg";
    }
}
