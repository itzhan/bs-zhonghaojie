package com.familyfinance.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.familyfinance.common.exception.BusinessException;
import com.familyfinance.dto.AccountDTO;
import com.familyfinance.entity.Account;
import com.familyfinance.mapper.AccountMapper;
import com.familyfinance.security.SecurityUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class AccountService {

    private final AccountMapper accountMapper;

    public List<Account> listByCurrentUser() {
        Long userId = SecurityUtil.getCurrentUserId();
        return accountMapper.selectList(
                new LambdaQueryWrapper<Account>()
                        .eq(Account::getUserId, userId)
                        .orderByAsc(Account::getSortOrder));
    }

    public List<Account> listByUserId(Long userId) {
        return accountMapper.selectList(
                new LambdaQueryWrapper<Account>()
                        .eq(Account::getUserId, userId)
                        .orderByAsc(Account::getSortOrder));
    }

    public Account getById(Long id) {
        Account account = accountMapper.selectById(id);
        if (account == null) throw new BusinessException("账户不存在");
        return account;
    }

    public Account create(AccountDTO dto) {
        Account account = new Account();
        account.setUserId(SecurityUtil.getCurrentUserId());
        account.setName(dto.getName());
        account.setType(dto.getType());
        account.setBalance(dto.getBalance() != null ? dto.getBalance() : 0L);
        account.setIcon(dto.getIcon());
        account.setColor(dto.getColor());
        account.setSortOrder(dto.getSortOrder() != null ? dto.getSortOrder() : 0);
        account.setStatus(1);
        account.setRemark(dto.getRemark());
        accountMapper.insert(account);
        return account;
    }

    public void update(Long id, AccountDTO dto) {
        Account account = accountMapper.selectById(id);
        if (account == null) throw new BusinessException("账户不存在");
        checkOwnership(account);
        account.setName(dto.getName());
        account.setType(dto.getType());
        if (dto.getBalance() != null) account.setBalance(dto.getBalance());
        if (dto.getIcon() != null) account.setIcon(dto.getIcon());
        if (dto.getColor() != null) account.setColor(dto.getColor());
        if (dto.getSortOrder() != null) account.setSortOrder(dto.getSortOrder());
        if (dto.getRemark() != null) account.setRemark(dto.getRemark());
        accountMapper.updateById(account);
    }

    public void delete(Long id) {
        Account account = accountMapper.selectById(id);
        if (account == null) throw new BusinessException("账户不存在");
        if (!SecurityUtil.isAdmin()) checkOwnership(account);
        accountMapper.deleteById(id);
    }

    public void updateBalance(Long accountId, Long amountDelta) {
        Account account = accountMapper.selectById(accountId);
        if (account == null) throw new BusinessException("账户不存在");
        account.setBalance(account.getBalance() + amountDelta);
        accountMapper.updateById(account);
    }

    private void checkOwnership(Account account) {
        if (!account.getUserId().equals(SecurityUtil.getCurrentUserId()) && !SecurityUtil.isAdmin()) {
            throw new BusinessException(403, "无权操作此账户");
        }
    }
}
