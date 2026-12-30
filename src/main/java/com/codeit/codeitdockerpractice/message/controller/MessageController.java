package com.codeit.codeitdockerpractice.message.controller;

import com.codeit.codeitdockerpractice.message.dto.MessageCreateRequest;
import com.codeit.codeitdockerpractice.message.dto.MessageResponse;
import com.codeit.codeitdockerpractice.message.service.MessageService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/messages")
public class MessageController {
    private final MessageService messageService;

    public MessageController(MessageService messageService) {
        this.messageService = messageService;
    }

    // 요청을 검증하고 저장한 뒤 201과 새 메시지의 URI를 반환한다.
    @PostMapping
    public ResponseEntity<MessageResponse> create(@Valid @RequestBody MessageCreateRequest req) {
        MessageResponse saved = messageService.create(req);
        return ResponseEntity.created(URI.create("/messages/" + saved.getId())).body(saved);
    }

    // 전체 메시지를 JSON 배열로 반환한다.
    @GetMapping
    public ResponseEntity<List<MessageResponse>> findAll() {
        return ResponseEntity.ok(messageService.findAll());
    }
}
