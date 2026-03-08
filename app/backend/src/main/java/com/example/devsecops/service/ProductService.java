package com.example.devsecops.service;

import com.example.devsecops.entity.ProductEntity;
import com.example.devsecops.model.Product;
import com.example.devsecops.repository.ProductRepository;
import jakarta.annotation.PostConstruct;
import java.math.BigDecimal;
import java.util.List;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;

@Service
public class ProductService {

  private final ProductRepository productRepository;

  public ProductService(ProductRepository productRepository) {
    this.productRepository = productRepository;
  }

  @PostConstruct
  public void seedCatalog() {
    List<ProductEntity> defaults =
        List.of(
            new ProductEntity("p-101", "Cloud Cost Dashboard", new BigDecimal("49.99"), true),
            new ProductEntity("p-102", "Security Baseline Pack", new BigDecimal("29.99"), true),
            new ProductEntity("p-103", "Incident Runbook Starter", new BigDecimal("19.99"), true));

    for (ProductEntity product : defaults) {
      if (!productRepository.existsById(product.getId())) {
        try {
          productRepository.save(product);
        } catch (DataIntegrityViolationException ignored) {
          // Another app instance inserted the same seed row during startup.
        }
      }
    }
  }

  public List<Product> getCatalog() {
    return productRepository.findAll().stream()
        .map(product -> new Product(product.getId(), product.getName(), product.getPrice(), product.isActive()))
        .toList();
  }
}
