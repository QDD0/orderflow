package org.example.orderflow.models;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Entity
@Table(name = "flyway_schema_history")
public class FlywaySchemaHistory {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer installedRank;

    @Column(name = "version")
    private String version;

    @Column(name = "description")
    private String description;

    @Column(name = "type")
    private String type;

    @Column(name = "script")
    private String script;

    @Column(name = "checksum")
    private Integer checksum;

    @Column(name = "installed_by")
    private String installedBy;

    @Column(name = "installed_on")
    private LocalDateTime installedOn;

    @Column(name = "execution_time")
    private LocalDateTime executionTime;

    @Column(name = "success")
    private Boolean success;
}
