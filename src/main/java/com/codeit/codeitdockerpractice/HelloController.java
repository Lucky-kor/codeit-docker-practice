package com.codeit.codeitdockerpractice;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HelloController {
    @GetMapping("/")
    public ResponseEntity getHello() {
        return ResponseEntity.ok("Hello World");
    }

    @GetMapping("/hello")
    public ResponseEntity getHello2() {
        return ResponseEntity.ok("Hello World");
    }
}
