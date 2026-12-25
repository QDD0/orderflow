package org.example.orderflow.services;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import software.amazon.awssdk.core.ResponseBytes;
import software.amazon.awssdk.core.sync.RequestBody;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.GetObjectRequest;
import software.amazon.awssdk.services.s3.model.GetObjectResponse;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;

import java.io.IOException;
import java.util.Locale;
import java.util.UUID;

@Service
public class B2StorageService {
    private final S3Client s3Client;

    @Value("${b2.bucket}")
    private String bucket;

    public B2StorageService(S3Client s3Client) {
        this.s3Client = s3Client;
    }

    public String uploadFile(MultipartFile file) throws IOException {
        return uploadFile(file, "products/", null);
    }

    public String uploadAvatarFile(MultipartFile file) throws IOException {
        String contentType = file.getContentType().toLowerCase(Locale.ROOT);
        String extension = switch (contentType) {
            case "image/png" -> ".png";
            case "image/jpeg" -> ".jpg";
            case "image/webp" -> ".webp";
            default -> throw new IllegalArgumentException("Unsupported avatar content type");
        };
        return uploadFile(file.getBytes(), contentType, "avatars/", extension);
    }

    public String uploadReviewFile(MultipartFile file) throws IOException {
        String contentType = file.getContentType().toLowerCase(Locale.ROOT);
        String extension = switch (contentType) {
            case "image/png" -> ".png";
            case "image/jpeg" -> ".jpg";
            case "image/webp" -> ".webp";
            default -> throw new IllegalArgumentException("Unsupported review photo content type");
        };
        return uploadFile(file, "reviews/", extension);
    }

    private String uploadFile(MultipartFile file, String directory, String forcedExtension)
            throws IOException {
        String extension = forcedExtension;
        if (extension == null) {
            String originalName = file.getOriginalFilename();
            extension = "";
            if (originalName != null && originalName.contains(".")) {
                extension = originalName.substring(originalName.lastIndexOf("."));
            }
        }

        String contentType = file.getContentType();
        String fileName = directory + UUID.randomUUID() + extension;
        PutObjectRequest request = createPutObjectRequest(fileName, contentType);
        s3Client.putObject(request, RequestBody.fromInputStream(file.getInputStream(), file.getSize()));
        return fileName;
    }

    public String uploadAvatarFile(byte[] bytes, String contentType) {
        String normalizedContentType = contentType.toLowerCase(Locale.ROOT);
        String extension = switch (normalizedContentType) {
            case "image/png" -> ".png";
            case "image/jpeg" -> ".jpg";
            case "image/webp" -> ".webp";
            default -> throw new IllegalArgumentException("Unsupported avatar content type");
        };
        return uploadFile(bytes, normalizedContentType, "avatars/", extension);
    }

    private String uploadFile(byte[] bytes, String contentType, String directory, String extension) {
        String fileName = directory + UUID.randomUUID() + extension;
        PutObjectRequest request = createPutObjectRequest(fileName, contentType);
        s3Client.putObject(request, RequestBody.fromBytes(bytes));
        return fileName;
    }

    private PutObjectRequest createPutObjectRequest(String fileName, String contentType) {
        return PutObjectRequest.builder()
                .bucket(bucket)
                .key(fileName)
                .contentType(
                        contentType != null
                                ? contentType
                                : "application/octet-stream"
                )
                .build();
    }

    public ResponseBytes<GetObjectResponse> getFile(String fileKey) {
        return s3Client.getObjectAsBytes(
                GetObjectRequest.builder()
                        .bucket(bucket)
                        .key(fileKey)
                        .build()
        );
    }
}
