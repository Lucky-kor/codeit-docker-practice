package com.codeit.codeitdockerpractice.message.dto;


import jakarta.validation.constraints.NotBlank;

public class MessageCreateRequest {
    // 내용이 없거나 공백뿐이면 요청을 거부한다.
    @NotBlank(message = "content는 비어 있을 수 없습니다.")
    private String content;

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
}
