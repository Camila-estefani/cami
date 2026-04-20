package com.proyecto.backend.controller;

import com.proyecto.backend.model.Producto;
import com.proyecto.backend.repository.ProductoRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@CrossOrigin(origins = "*")  // Permite peticiones desde el frontend Angular
public class DatosController {

    @Autowired
    private ProductoRepository productoRepository;

    // Endpoint principal requerido por la practica
    @GetMapping("/datos")
    public ResponseEntity<List<Producto>> getDatos() {
        List<Producto> productos = productoRepository.findAll();
        return ResponseEntity.ok(productos);
    }

    @GetMapping("/health")
    public ResponseEntity<String> health() {
        return ResponseEntity.ok("Backend OK");
    }
}
