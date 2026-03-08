package com.familyfinance.dto;

import lombok.Data;
import javax.validation.constraints.NotNull;
import java.time.LocalDate;
import java.util.List;

@Data
public class TransactionDTO {
    @NotNull(message = "账户ID不能为空")
    private Long accountId;

    private Long transferAccountId;

    private Long categoryId;

    @NotNull(message = "交易类型不能为空")
    private Integer type;

    @NotNull(message = "金额不能为空")
    private Long amount;

    private String description;

    @NotNull(message = "交易日期不能为空")
    private LocalDate transactionDate;

    private List<Long> tagIds;
}
