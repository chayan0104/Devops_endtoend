package com.example.devsecops.controller;

import com.example.devsecops.model.Product;
import com.example.devsecops.service.ProductService;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1")
public class ProductController {

  private final ProductService productService;

  public ProductController(ProductService productService) {
    this.productService = productService;
  }

  @GetMapping("/health")
  public ResponseEntity<Map<String, Object>> health() {
    return ResponseEntity.ok(
        Map.of(
            "status", "UP",
            "service", "devsecops-backend",
            "timestamp", Instant.now().toString()));
  }

  @GetMapping("/products")
  public ResponseEntity<List<Product>> products() {
    return ResponseEntity.ok(productService.getCatalog());
  }

  @GetMapping("/version")
  public ResponseEntity<Map<String, String>> version() {
    return ResponseEntity.ok(Map.of("version", "0.1.0"));
  }
}
