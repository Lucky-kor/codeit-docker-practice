package com.codeit.codeitdockerpractice;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

// DB 조회 없이 두 경로에서 같은 인사말을 반환한다.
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
