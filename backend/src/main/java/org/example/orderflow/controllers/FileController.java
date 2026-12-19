package org.example.orderflow.controllers;

import org.example.orderflow.services.B2StorageService;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.Map;

import software.amazon.awssdk.core.ResponseBytes;
import software.amazon.awssdk.services.s3.model.GetObjectResponse;
import software.amazon.awssdk.services.s3.model.NoSuchKeyException;

@RestController
@RequestMapping("/files")
public class FileController {
    private final B2StorageService storageService;

    public FileController(B2StorageService storageService) {
        this.storageService = storageService;
    }

    @PostMapping("/upload")
    public ResponseEntity<?> upload(@RequestParam("file") MultipartFile file) throws IOException {
        if (file.isEmpty()) {
            return ResponseEntity.badRequest()
                    .body("Файл пустой");
        }

        String fileKey = storageService.uploadFile(file);
        return ResponseEntity.ok(
                Map.of("fileKey", fileKey)
        );
    }

    @GetMapping("/view")
    public ResponseEntity<?> view(@RequestParam("key") String fileKey) {
        if (!fileKey.startsWith("products/") || fileKey.contains("..")) {
            return ResponseEntity.badRequest().body("Некорректный ключ фотографии");
        }

        try {
            ResponseBytes<GetObjectResponse> file = storageService.getFile(fileKey);
            String contentType = file.response().contentType();
            MediaType mediaType = contentType != null
                    ? MediaType.parseMediaType(contentType)
                    : MediaType.APPLICATION_OCTET_STREAM;

            return ResponseEntity.ok()
                    .contentType(mediaType)
                    .body(file.asByteArray());
        } catch (NoSuchKeyException e) {
            return ResponseEntity.notFound().build();
        }
    }
}