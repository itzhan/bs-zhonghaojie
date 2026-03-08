package com.familyfinance.vo;

import lombok.Data;
import java.util.List;

@Data
public class CategoryVO {
    private Long id;
    private Long parentId;
    private String name;
    private Integer type;
    private String icon;
    private Integer sortOrder;
    private Long userId;
    private List<CategoryVO> children;
}
