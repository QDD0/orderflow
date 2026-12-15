package org.example.orderflow.controllers;

import org.example.orderflow.services.B2StorageService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.Map;

@RestController
@RequestMapping("/files")
public class FileController {
    private final B2StorageService storageService;

    public FileController(B2StorageService storageService) {
        this.storageService = storageService;
    }

    @PostMapping("/upload")
    public ResponseEntity<?> upload(
            @RequestParam("file") MultipartFile file
    ) throws IOException {

        if (file.isEmpty()) {
            return ResponseEntity.badRequest()
                    .body("Файл пустой");
        }

        String fileKey = storageService.uploadFile(file);
        return ResponseEntity.ok(
                Map.of("fileKey", fileKey)
        );
    }
}