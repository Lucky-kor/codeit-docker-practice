package com.codeit.codeitdockerpractice.message.repository;

import com.codeit.codeitdockerpractice.message.entiry.Message;
import org.springframework.data.jpa.repository.JpaRepository;

// JpaRepository에서 저장과 전체 조회 기능을 상속받는다.
public interface MessageRepository extends JpaRepository<Message, Long> {
}
