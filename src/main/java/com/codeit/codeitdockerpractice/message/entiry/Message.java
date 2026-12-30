package com.codeit.codeitdockerpractice.message.entiry;

import jakarta.persistence.*;
import java.time.LocalDateTime;

// 메시지 한 건을 messages 테이블의 한 행에 매핑한다.
@Entity
@Table(name = "messages")
public class Message {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 500)
    private String content;

    @Column(nullable = false)
    private LocalDateTime createdAt;

    protected Message() {}

    public Message(String content) {
        this.content = content;
        this.createdAt = LocalDateTime.now();
    }

    public Long getId() { return id; }
    public String getContent() { return content; }
    public LocalDateTime getCreatedAt() { return createdAt; }
}
