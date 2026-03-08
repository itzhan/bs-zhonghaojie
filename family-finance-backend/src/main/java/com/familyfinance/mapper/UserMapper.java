package com.familyfinance.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.familyfinance.entity.User;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface UserMapper extends BaseMapper<User> {
}
