package org.example.apigateway.version;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
public class VersionController {

    @Value("${app.version}")
    private String version;

    @GetMapping("/api/gateway/version")
    public Map<String, String> version() {
        return Map.of("service", "api-gateway", "version", version);
    }
}