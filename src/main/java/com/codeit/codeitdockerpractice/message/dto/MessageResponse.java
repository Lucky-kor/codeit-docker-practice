package com.codeit.codeitdockerpractice.message.dto;

import java.time.LocalDateTime;

// 저장된 메시지의 ID, 내용, 생성 시각을 응답으로 전달한다.
public class MessageResponse {
    private Long id;
    private String content;
    private LocalDateTime createdAt;

    public MessageResponse(Long id, String content, LocalDateTime createdAt) {
        this.id = id; this.content = content; this.createdAt = createdAt;
    }

    public Long getId() { return id; }
    public String getContent() { return content; }
    public LocalDateTime getCreatedAt() { return createdAt; }
}
