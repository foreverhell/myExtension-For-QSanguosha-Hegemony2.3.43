--[[********************************************************************
	Copyright (c) 2013-2015 Mogara

  This file is part of QSanguosha-Hegemony.

  This game is free software; you can redistribute it and/or
  modify it under the terms of the GNU General Public License as
  published by the Free Software Foundation; either version 3.0
  of the License, or (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
  General Public License for more details.

  See the LICENSE file for more details.

  Mogara
*********************************************************************]]

--王平
local jiejianglve_skill = {}
jiejianglve_skill.name = "jiejianglve"
table.insert(sgs.ai_skills, jiejianglve_skill)
jiejianglve_skill.getTurnUseCard = function(self, inclusive)
    if self.player:getMark("@strategy") < 1 then return end
    return sgs.Card_Parse("#jiejianglveCard:.:&jiejianglve")
end

sgs.ai_skill_use_func["#jiejianglveCard"] = function(card, use, self)
    use.card = card
end

sgs.ai_use_priority.jiejianglveCard = 9.2

sgs.ai_skill_choice["startcommand_jiejianglve"] = function(self, choices)
    Global_room:writeToConsole(choices)
    choices = choices:split("+")
    if table.contains(choices, "command5") then
        local faceup, not_faceup = 0, 0
        for _, friend in ipairs(self.friends_noself) do
            if self:isFriendWith(friend) then
                if friend:faceUp() then
                    faceup = faceup + 1
                else
                    not_faceup = not_faceup + 1
                end
            end
            if not_faceup > faceup and not_faceup > 1 then
                return "command5"
            end
        end
    end
    local commands = {"command1", "command2", "command4", "command3", "command6", "command5"}--索引大小代表优先级，注意不是原顺序
    local command_value1 = table.indexOf(commands,choices[1])
    local command_value2 = table.indexOf(commands,choices[2])
    local index = math.min(command_value1,command_value2)
    return commands[index]
end

sgs.ai_skill_choice["docommand_jiejianglve"] = function(self, choices, data)
    local source = data:toPlayer()
    local index = self.player:getMark("command_index")
    if self.player:getActualGeneral1():getKingdom() == "careerist" then
        return "yes"
    end
    if index == 4 then
        if self.player:getMark("command4_effect") > 0 then
            return "yes"
        end
        if self.player:hasSkill("xuanhuo") and not source:hasUsed("XuanhuoAttachCard") and source:getHandcardNum() > 5 then
            return "no"
        end
    end
    if index == 5 then
        if not self.player:faceUp() then
            return "yes"
        end
        return "no"
    end
    if index == 6 then
        if (self.player:getEquips():length() < 4
        and self.player:getHandcardNum() <= (self.player:hasSkills("xuanhuoattach|paoxiao") and 5 or 4))
        or (self:isWeak() and self:getCardsNum("Peach") + self:getCardsNum("Analeptic") == 0) then
            return "yes"
        end
        return "no"
    end
    return "yes"
end

sgs.ai_skill_playerchosen["command_jiejianglve"] = sgs.ai_skill_playerchosen.damage

sgs.ai_skill_choice["jiejianglve"] = function(self, choices, data)--ai势力召唤
    choices = choices:split("+")
    if table.contains(choices,"show_head_general") and (self.player:inHeadSkills("jianxiong") or self.player:inHeadSkills("rende")
        or self.player:inHeadSkills("zhiheng") or self.player:inHeadSkills("guidao"))--君主替换
        and sgs.GetConfig("EnableLordConvertion", true) and self.player:getMark("Global_RoundCount") <= 1  then
        return "show_deputy_general"
    end
    if table.contains(choices,"show_both_generals") then
        local wuhu_show_head, wuhu_show_deputy = false,false
        local xuanhuo_priority = {"paoxiao", "tieqi", "kuanggu", "liegong", "wusheng", "longdan"}
        for _, skill in ipairs(xuanhuo_priority) do--有顺序优先度
            if self.player:hasSkill(skill) then
                if self.player:inHeadSkills(skill) then
                    wuhu_show_deputy = true
                    break
                else
                    wuhu_show_head = true
                    break
                end
            end
        end
        if wuhu_show_deputy then
            return "show_deputy_general"
        end
        if wuhu_show_head then
            return "show_head_general"
        end
        return "show_both_generals"
    end
    if table.contains(choices,"show_deputy_general") then
        return "show_deputy_general"
    end
    if table.contains(choices,"show_head_general") then
        return "show_head_general"
    end
    return choices[1]
end

sgs.ai_choicemade_filter.skillChoice["jiejianglve"] = function(self, player, promptlist)
	local current = self.room:getCurrent()
	if not player:hasShownOneGeneral() then
		local choice = promptlist[#promptlist]
		if choice == "cancel" and (player:canShowGeneral("h") or player:canShowGeneral("d")) then
			sgs.updateIntention(player, current, 80)
		end
	end
end

--潘淑
sgs.ai_skill_choice.jiezhiren = function(self, choices, data)
    for _, p in pairs(self.enemies) do
        if p:isFemale() then
            if p:getTreasure() or p:getArmor() or p:getOffensiveHorse() then
                if p:getArmor() and p:getEquips():length() == 1 then
                    local armor = p:getArmor()
                    if armor:objectName() == "PeaceSpell" and p:getHp() <= 1 then
                        continue
                    elseif armor:objectName() == "SilverLion" and p:getLostHp() >= 1 then
                        continue
                    elseif p:hasShownSkill("bazhen") or p:hasShownSkill("taidan") then
                        continue
                    end
                end
                return "discardEquip"
            end
        end
    end
    return "guanxing"
end

sgs.ai_skill_playerchosen.jiezhiren = function(self, targets)
    for _, p in pairs(self.enemies) do
        if p:isFemale() then
            if p:getTreasure() or p:getArmor() then
                return p
            end
        end
    end
    return ""
end

sgs.ai_skill_cardchosen.jiezhiren = function(self, who, flags, method, disable_list)
    local armor = who:getArmor()
    local treasure = who:getTreasure()
    local offHorse = who:getOffensiveHorse()
    if treasure then
        return treasure:getEffectiveId()
    elseif armor then
        return armor:getEffectiveId()
    elseif offHorse then
        return offHorse:getEffectiveId()
    end
    return self:askForCardChosen(who, flags, "jiezhiren", method, disable_list)
end

--关羽
sgs.ai_skill_invoke.jienuzhan = function(self, data)
	return true
end

--诸葛亮
sgs.ai_skill_invoke.jieguanxing = function(self, data)
	return true
end
sgs.ai_skill_invoke.jieguanxing_jiangwei = function(self, data)
	return true
end

--南华老仙
local jiejinghe_skill = {}
jiejinghe_skill.name = "jiejinghe"
table.insert(sgs.ai_skills, jiejinghe_skill)
jiejinghe_skill.getTurnUseCard = function(self, inclusive)
    if self.player:hasUsed("#jiejingheCard") then return false end
    return sgs.Card_Parse("#jiejingheCard:.:&jiejinghe")
end
sgs.ai_skill_use_func["#jiejingheCard"] = function(card, use, self)
    use.card = card
end
sgs.ai_skill_playerchosen.jiejingheCard = function(self, targets)
    local skill_list = {"lundao", "guanyue", "yanzheng", "leiji_tianshu", "yinbing", "huoqi", "guizhu", "xianshou"}
    if self.player:getMark("jiejinghe_Acquire") > 0 then
        local skill_number = self.player:getMark("jiejinghe_Acquire")
        if skill_number == 3 then
            local maybeResult1 = {}
            local maybeResult2 = {}
            local friendsByAction = sgs.SPlayerList()
            local room = self.player:getRoom()
            friendsByAction = room:getAlivePlayers()
            room:sortByActionOrder(friendsByAction)
            for _, p in sgs.qlist(friendsByAction) do
                if p:objectName() ~= self.player:objectName() and self.player:isFriendWith(p) and p:getHandcardNum() >= 3 then
                    if not p:getCards("j"):isEmpty() then
                        table.insert(maybeResult1, p)
                    elseif p:hasShownSkill("lirang") then
                        table.insert(maybeResult1, p)
                    else
                        table.insert(maybeResult2, p)
                    end
                end
            end
            if #maybeResult1 > 0 then
                return maybeResult1[1]
            elseif #maybeResult2 > 0 then
                return maybeResult2[1]
            end
        elseif skill_number == 5 then
            local miheng = sgs.findPlayerByShownSkillName("kuangcai")
            local lvbu = sgs.findPlayerByShownSkillName("wushuang")
            local lvlingqi = sgs.findPlayerByShownSkillName("zhuangrong")
            if miheng and self.player:isFriendWith(miheng) and not self:willSkipPlayPhase(miheng) then
                return miheng
            elseif lvlingqi and self.player:isFriendWith(lvlingqi) and not self:willSkipPlayPhase(lvlingqi) then
                return lvlingqi
            elseif lvbu and self.player:isFriendWith(lvbu) and not self:willSkipPlayPhase(lvbu) then
                return lvbu
            end
        elseif skill_number == 7 then
            local miheng = sgs.findPlayerByShownSkillName("kuangcai")
            local huatuo = sgs.findPlayerByShownSkillName("jijiu")
            local lvlingqi = sgs.findPlayerByShownSkillName("zhuangrong")
            local hetaihou = sgs.findPlayerByShownSkillName("zhendu")
            local yuanshao = sgs.findPlayerByShownSkillName("luanji")
            local beimihu = sgs.findPlayerByShownSkillName("guishu")
            if huatuo and self.player:isFriendWith(huatuo) then
                return huatuo
            elseif miheng and self.player:isFriendWith(miheng) and not self:willSkipPlayPhase(miheng) then
                return miheng
            elseif lvlingqi and self.player:isFriendWith(lvlingqi) and not self:willSkipPlayPhase(lvlingqi) then
                return lvlingqi
            elseif beimihu and self.player:isFriendWith(beimihu) and not self:willSkipPlayPhase(beimihu) then
                return beimihu
            elseif hetaihou and self.player:isFriendWith(hetaihou) then
                return hetaihou
            elseif yuanshao and self.player:isFriendWith(yuanshao) and not self:willSkipPlayPhase(yuanshao) then
                return yuanshao
            end
        end
    end
    for _, p in pairs(self.friends) do
        if self.player:objectName() == p:objectName() then
            return p
        end
    end
    return ""
end
sgs.ai_skill_invoke.guizhu = function(self, data)
    local yuanshu = sgs.findPlayerByShownSkillName("weidi")
	if yuanshu and self:isEnemy(yuanshu) and yuanshu:getPhase() <= sgs.Player_Play and not 
    yuanshu:hasUsed("WeidiCard") then return false end
    return true
end

sgs.ai_use_priority.jiejingheCard = 8.9

--祖茂
sgs.ai_skill_invoke.jieyinbing = function(self, data)
    if self.player:hasSkill("huashen") then return false end
	return true
end
sgs.ai_skill_playerchosen.jieyinbing = function(self, targets)
    local junsun = sgs.findPlayerByShownSkillName("jubao")
    if junsun and junsun:isAlive() and self.player:isFriendWith(junsun) then
        return junsun
    end
    if self.player:hasSkills("yinghun_sunjian|hunshang") then
        for _, p in sgs.qlist(targets) do
            if p:objectName() == self.player:objectName() then return p end
        end
    end
    for _, p in sgs.qlist(targets) do
        if self.player:isFriendWith(p) then
            if p:hasSkills("diancai|jieyicheng|haoshi|zhukou|jutian|jieyin|guose") then
                if not p:hasSkills("jiebuqu|tianxiang") then
                    return p
                end
            end
        end
    end
    
    for _, p in sgs.qlist(targets) do
        if p:objectName() == self.player:objectName() then return p end
    end
    return nil
end

--徐晃
sgs.ai_skill_invoke.jiejiezi = function(self, data)
    if self.player:hasShownSkill("jiejiezi") then return true end
	local yuanshu = sgs.findPlayerByShownSkillName("weidi")
	if yuanshu and self:isEnemy(yuanshu) and yuanshu:getPhase() <= sgs.Player_Play and not yuanshu:hasUsed("WeidiCard")
    then return false end
	return true
end

--孙坚
sgs.ai_skill_invoke.jiepolu = function(self, data)
    local yuanshu = sgs.findPlayerByShownSkillName("weidi")
	if yuanshu and self:isEnemy(yuanshu) and yuanshu:getPhase() <= sgs.Player_Play and not yuanshu:hasUsed("WeidiCard")
    then return false end
    if #self.friends_noself > 0 or self.player:isAlive() then return true end
    return false
end
sgs.ai_skill_playerchosen.jiepolu = function(self, targets)
    local result = {}
    for _, p in ipairs(self.friends) do
        if p:isAlive() then
            table.insert(result, p)
        end
    end
    return result
end

--张辽
local jiezhengbing_skill = {}
jiezhengbing_skill.name = "jiezhengbing"
table.insert(sgs.ai_skills, jiezhengbing_skill)
jiezhengbing_skill.getTurnUseCard = function(self, inclusive)
    if self.player:hasUsed("#jiezhengbingCard") then return false end
    local unpreferedCards = {}
	local cards = sgs.QList2Table(self.player:getHandcards())
    local hecards = self.player:getCards("he")
    local hasCross = false
    for _, c in sgs.qlist(hecards) do
        if c:isKindOf("Crossbow") then
            hasCross = true
            break
        end
    end
    if self:getCardsNum("Slash") > 1 and not hasCross then
		self:sortByKeepValue(cards)
		for _, card in ipairs(cards) do
			if card:isKindOf("Slash") then
                if self.player:hasFlag("luamibeiNoCommand") and card:getTag("luamibeiRecord") and 
                card:getTag("luamibeiRecord"):toInt() == 1 then
                    continue
                end
                table.insert(unpreferedCards, card:getEffectiveId()) 
            end
		end
		--table.remove(unpreferedCards, 1)
        if (#cards - 2) >= self.player:getHp() then 
            return sgs.Card_Parse("#jiezhengbingCard:" .. unpreferedCards[1] .. ":&jiezhengbing")
        end
	end
    local num = self:getCardsNum("Jink") - 1
	if self.player:getArmor() then num = num + 1 end
	if num > 0 then
		for _, card in ipairs(cards) do
			if card:isKindOf("Jink") and num > 0 then
				table.insert(unpreferedCards, card:getEffectiveId())
				num = num - 1
			end
		end
	end
	for _, card in ipairs(cards) do
		if (card:isKindOf("Weapon") and self.player:getHandcardNum() < 3) or card:isKindOf("OffensiveHorse")
			or self:getSameEquip(card, self.player) or card:isKindOf("AmazingGrace") or card:isKindOf("Lightning") then
			table.insert(unpreferedCards, card:getEffectiveId())
		end
	end

	if self.player:getWeapon() and self.player:getHandcardNum() < 3 then
		table.insert(unpreferedCards, self.player:getWeapon():getEffectiveId())
	end

	if self.player:getOffensiveHorse() and self.player:getWeapon() then
		table.insert(unpreferedCards, self.player:getOffensiveHorse():getEffectiveId())
	end

	for index = #unpreferedCards, 1, -1 do
		if not self.player:isJilei(sgs.Sanguosha:getCard(unpreferedCards[index])) then 
            return sgs.Card_Parse("#jiezhengbingCard:" .. unpreferedCards[index] .. ":&jiezhengbing")
        end
	end
    local card_id = self:askForDiscard("dummyreason", 1, 1, false, true)
    return sgs.Card_Parse("#jiezhengbingCard:" .. card_id[1] .. ":&jiezhengbing" )
end

sgs.ai_skill_use_func["#jiezhengbingCard"] = function(card, use, self)
    use.card = card
end
sgs.ai_use_priority.jiezhengbingCard = 4.2

--许褚
local jiexiechan_skill = {}
jiexiechan_skill.name = "jiexiechan"
table.insert(sgs.ai_skills, jiexiechan_skill)
jiexiechan_skill.getTurnUseCard = function(self, inclusive)
    if self.player:getMark("@jiexiechan") < 1 or self.player:getMark("##luoyi") < 1 then return false end
    if self:getCardsNum("Slash") == 0 then return false end
    return sgs.Card_Parse("#jiexiechanCard:.:&jiexiechan")
end

sgs.ai_skill_use_func["#jiexiechanCard"] = function(card, use, self)
    for _, enemy in pairs(self.enemies) do
        if enemy:getHandcardNum() <= 3 and not enemy:isKongcheng() and not enemy:isRemoved() and not (enemy:hasShownSkill("gongqing") 
        and self:getAttackRange() < 3) and not enemy:hasArmorEffect("SilverLion") and not enemy:hasShownSkill("jiebuqu") then
            if (enemy:hasShownSkill("wusheng") and enemy:getHandcardNum() > 1) or (enemy:hasShownSkill("wushuang") and 
            self:getCardsNum("Slash") < 2) then
                continue
            end
            use.card = card
            if use.to then
                use.to:append(enemy)
                break
            end
        end
    end
end

sgs.ai_use_priority.jiexiechanCard = 7.2

--甘宁
sgs.ai_skill_invoke.jiefenwei = function(self, data)
    local use = data:toCardUse()
    assert(use)
    local card = use.card
    local tos = sgs.QList2Table(use.to)
    if not use or not card or not use.from then return false end
    local jiefenwei_value = 0
	local evaluate_value = 0
    local result = {}
	for _,p in sgs.qlist(self.room:getAlivePlayers()) do
		if sgs.isAnjiang(p) then
            evaluate_value = evaluate_value + 1
		elseif self.player:isFriendWith(p) then
			jiefenwei_value = jiefenwei_value + 1
		end
	end
    if use and card:isKindOf("IronChain") then return false end
    if evaluate_value >= 3 then --暗将较多，局势明朗再发动
        return false
    elseif jiefenwei_value >= 3 then --队友至少3名时
        if card:isKindOf("ArcheryAttack") or card:isKindOf("SavageAssault") then
            if self.player:isRemoved() then return false end
            for _, p in pairs(tos) do
                if (self:isFriend(p) or self.player:isFriendWith(p)) and not p:isRemoved() then
                    table.insert(result, p)
                end
            end
            if #result == 1 then table.remove(result, 1) end
        --[[elseif card:isKindOf("FightTogether") and use.to:contains(self.player) then
            for _, p in pairs(tos) do
                if self.player:isFriendWith(p) and not p:isChained() then
                    table.insert(result, p)
                end
            end]]
        elseif card:isKindOf("Duel") and use.from:hasShownSkills("luoyi|wushuang|wushuang_lvlingqi") then
            for _, p in pairs(tos) do
                if (self:isFriend(p) or self.player:isFriendWith(p)) and self:isWeak(p) then
                    table.insert(result, p)
                end
            end
        elseif (card:isKindOf("AwaitExhausted") and #self.enemies >= 3 and use.to:contains(self.enemies[1])) or
        (card:isKindOf("BurningCamps") and self.player:isFriendWith(tos[1])) then
            for _, p in pairs(tos) do
                table.insert(result, p)
            end
        elseif card:isKindOf("AmazingGrace") or card:isKindOf("GodSalvation") then
            local yuanshu = sgs.findPlayerByShownSkillName("weidi")
            for _, p in pairs(tos) do
                if not self:isFriend(p) and not self.player:isFriendWith(p) then
                    table.insert(result, p)
                elseif card:isKindOf("AmazingGrace") and yuanshu and yuanshu:getPhase() <= sgs.Player_Play and not
                yuanshu:hasUsed("WeidiCard") then
                    table.insert(result, p)
                end
            end
        elseif card:isKindOf("AllianceFeast") then
            if not self.player:isFriendWith(use.from) and #tos >= 3 then
                local yuanshu = sgs.findPlayerByShownSkillName("weidi")
                for _, p in pairs(tos) do
                    if not self.player:isFriendWith(p) then
                        table.insert(result, p)
                    elseif yuanshu and yuanshu:getPhase() <= sgs.Player_Play and not yuanshu:hasUsed("WeidiCard") then
                        table.insert(result, p)
                    end
                end
            end
        end
    else --队友最多两名时帮助盟军
        if card:isKindOf("ArcheryAttack") or card:isKindOf("SavageAssault") then
            if self.player:isRemoved() or self:isFriendWith(use.from) then
                return false
            else
                for _, p in pairs(tos) do
                    if self:isFriend(p) then
                        table.insert(result, p)
                    end
                end
            end
        --[[elseif card:isKindOf("FightTogether") and use.to:contains(self.player) then --这个会闪退
            for _, p in pairs(tos) do
                if self:isFriend(p) and not p:isChained() then
                    table.insert(result, p)
                end
            end]]
        elseif card:isKindOf("Duel") and use.from:hasShownSkills("luoyi|wushuang|wushuang_lvlingqi") then
            if self:isFriend(use.from) then
                return false
            else
                for _, p in pairs(tos) do
                    if self:isFriend(p) then
                        table.insert(result, p)
                    end
                end
            end
        elseif (card:isKindOf("AwaitExhausted") and #self.enemies >= 3 and use.to:contains(self.enemies[1])) or
        (card:isKindOf("BurningCamps") and self:isFriend(tos[1])) then
            for _, p in pairs(tos) do
                table.insert(result, p)
            end
        elseif card:isKindOf("AmazingGrace") or card:isKindOf("GodSalvation") then
            local yuanshu = sgs.findPlayerByShownSkillName("weidi")
            for _, p in pairs(tos) do
                if card:isKindOf("AmazingGrace") and yuanshu and self:isEnemy(yuanshu) and yuanshu:getPhase() <= sgs.Player_Play 
                and not yuanshu:hasUsed("WeidiCard") then
                    table.insert(result, p)
                elseif not self:isFriend(p) then
                    table.insert(result, p)
                end
            end
        elseif card:isKindOf("AllianceFeast") then
            if not self:isFriend(use.from) and #tos >= 3 then
                local yuanshu = sgs.findPlayerByShownSkillName("weidi")
                for _, p in pairs(tos) do
                    if not self:isFriend(p) then
                        table.insert(result, p)
                    elseif yuanshu and yuanshu:getPhase() <= sgs.Player_Play and not yuanshu:hasUsed("WeidiCard") then
                        table.insert(result, p)
                    end
                end
            end
        end
    end
    if #result > 0 then
        self.jiefenweiTarget = result
        return true 
    end
    return false
end

sgs.ai_skill_playerchosen.jiefenwei = function(self, targets)
    if self.jiefenweiTarget then return self.jiefenweiTarget end
    return {}
end

--吕范
sgs.ai_skill_invoke.jiediaodu = function(self, data)
	return true
end

sgs.ai_skill_playerchosen["jiediaodu_take"] = function(self, targets)
    for _, hcard in sgs.qlist(self.player:getCards("e")) do
        if hcard:isKindOf("siming") then continue end
        if hcard:objectName() == "PeaceSpell" and self.player:getHp() == 1 then
            return self.room:getCurrent()
        elseif hcard:objectName() == "SilverLion" and self.player:getLostHp() >= 1 then
            return self.room:getCurrent()
        elseif self.player:hasShownSkills(sgs.lose_equip_skill) then
            return self.room:getCurrent()
        end
    end
    for _, p in sgs.qlist(targets) do
        if p:hasShownSkills(sgs.lose_equip_skill) then
            return p
        end
    end
    for _, p in sgs.qlist(targets) do
        if self:needToThrowArmor(p) then
            return p
        end
    end
    if self.player:hasShownSkills(sgs.lose_equip_skill) and self.player:getCards("e"):length() == 0 then
        for _, p in sgs.qlist(targets) do
            if p:objectName() == self.player:objectName() then
                continue
            end
            for _, hcard in sgs.qlist(p:getCards("e")) do
                if hcard:isKindOf("siming") then continue end
                if hcard:objectName() == "PeaceSpell" and p:getHp() == 1 then
                    return p
                elseif hcard:objectName() == "SilverLion" and p:getLostHp() >= 1 then
                    return p
                elseif hcard:objectName() == "Breastplate" and self.player:getHp() <= 2 and p:getHp() > 1 then
                    return p
                end
            end
        end
        for _, p in sgs.qlist(targets) do
            if p:objectName() == self.player:objectName() then
                continue
            end
            if not p:getEquips():isEmpty() then
                return p
            end
        end
    end
    if self.player:getEquips():length() == 1 and self.player:hasTreasure("WoodenOx") and 
    self.player:getPile("wooden_ox"):length() > 0 then
        return {}
    end
    return self.player
end
sgs.ai_skill_playerchosen["jiediaodu_give"] = function(self, targets)
    local diaodu_card
    if self.diaodu_id then
        diaodu_card = sgs.Sanguosha:getCard(self.diaodu_id)
    end
    for _, p in sgs.qlist(targets) do
        if p:hasShownSkills(sgs.lose_equip_skill) and self.player:isFriendWith(p) and not self:willSkipPlayPhase(p) then
            return p
        end
    end
    local AssistTarget = self:AssistTarget()
    if AssistTarget and targets:contains(AssistTarget) and not self:willSkipPlayPhase(AssistTarget) and 
    self.player:isFriendWith(AssistTarget) then
        return AssistTarget
    end
    if diaodu_card then
        if diaodu_card:isKindOf("EquipCard") and self:getSameEquip(diaodu_card) then--重复装备
            for _,p in sgs.qlist(targets) do
                if self.player:isFriendWith(p) and not self:willSkipPlayPhase(p) and not self:getSameEquip(diaodu_card, p)
                and self:playerGetRound(p, self.player) < self.room:alivePlayerCount() / 2 then
                    return p
                end
            end
        end
        --[[
        local c, friend = self:getCardNeedPlayer({diaodu_card})--这样给装备是否合适？
        if c and friend and self:isFriendWith(friend) and self:isFriendWith(friend) and targets:contains(friend) then
        return friend
        end]]
    end
    return {}
end

sgs.ai_skill_cardchosen.jiediaodu = function(self, who, flags, method, disable_list)
	self.diaodu_id = nil
	if who:objectName() == self.player:objectName() then--指针是可以判定等于的，severplayer类型，但是who是否会是player类型？
		for _, hcard in sgs.qlist(self.player:getCards("e")) do
            if hcard:objectName() == "PeaceSpell" and self.player:getHp() == 1 then
                self.diaodu_id = hcard:getEffectiveId()
				return self.diaodu_id
            elseif hcard:objectName() == "SilverLion" and self.player:getLostHp() >= 1 then
                self.diaodu_id = hcard:getEffectiveId()
				return self.diaodu_id
            elseif hcard:objectName() == "Breastplate" and self.player:getHp() <= 2 and who:getHp() > 1 then
                self.diaodu_id = hcard:getEffectiveId()
                return self.diaodu_id
            elseif hcard:isKindOf("OffensiveHorse") or hcard:isKindOf("DefensiveHorse") or hcard:isKindOf("SixDragons") then
                self.diaodu_id = hcard:getEffectiveId()
                return self.diaodu_id
            elseif hcard:objectName() == "WoodenOx" and self.player:getPile("wooden_ox"):length() < 1 then
                self.diaodu_id = hcard:getEffectiveId()
                return self.diaodu_id
            elseif hcard:objectName() == "LuminousPearl" then
                self.diaodu_id = hcard:getEffectiveId()
                return self.diaodu_id
            elseif not hcard:isKindOf("Armor") and not hcard:isKindOf("Treasure") then
                self.diaodu_id = hcard:getEffectiveId()
                return self.diaodu_id
            end
		end
	end
	self.diaodu_id = self:askForCardChosen(who, flags, "diaodu_snatch", method, disable_list)
	return self.diaodu_id
end

sgs.ai_skill_choice.jiediaodu = function(self, choices, data)
	return "yes"
end

--夏侯惇
sgs.ai_skill_cardchosen.ganglie = sgs.ai_skill_cardchosen.jianchu
sgs.ai_skill_invoke.jieqingjian = function(self, data)
    if #self.friends_noself <= 0 then return false end 
	return true
end
sgs.ai_skill_askforyiji.jieqingjian = sgs.ai_skill_askforyiji.yiji

--臧霸
sgs.ai_skill_invoke.jiehengjiang = function(self, data)
	local current = self.room:getCurrent()
	if self:isFriend(current) then
		return false
	else
		return true
	end
end

--祝融
sgs.ai_skill_cardchosen.jielierenPindian = function(self, who, flags, method, disable_list)
    if who:hasSkills(sgs.lose_equip_skill) then
		return self:askForCardChosen(who, "h", "jielieren", method, disable_list)
	end
    if who:getCards("e"):length() >= 1 then
        local use = self.player:getTag("jielieren_cardUsed"):toCardUse()
        if who:getArmor() then
            local armor = who:getArmor()
			if armor:objectName() == "PeaceSpell" and who:getHp() <= 1 then 
                if use.card:isKindOf("Fire_slash") or use.card:isKindOf("Thunder_slash") then
                    return armor:getEffectiveId()
                end
            end
            if armor:objectName() == "Vine" then
                if use.card:isKindOf("Fire_slash") then
                    return self:askForCardChosen(who, flags, "jielieren", method, disable_list)
                else
                    return armor:getEffectiveId()
                end
            end
            if armor:objectName() == "SilverLion" and who:getLostHp() > 0 then
                return self:askForCardChosen(who, flags, "jielieren", method, disable_list)
            end
            return armor:getEffectiveId()
        elseif who:getTreasure() then
            return who:getTreasure():getEffectiveId()
        elseif who:getDefensiveHorse() then
            return who:getDefensiveHorse():getEffectiveId()
        end
    else
        return self:askForCardChosen(who, flags, "jielieren", method, disable_list)
    end
end

--王基
sgs.ai_skill_invoke.jinqu = function(self, data)
    local handcardNum = self.player:getHandcardNum()
    local x = self.player:getMark("#qizhi-turn")
    local isJinqu = false
    if x == 1 then
        if handcardNum == 0 and not self:needKongcheng() and not self.player:getMark("##mingfa") then
            isJinqu = true
        end
    elseif x >= 2 then
        if x >= handcardNum then
            if handcardNum == 0 and self:needKongcheng() then
                isJinqu = false
            else
                isJinqu = true
            end
        else
            isJinqu = false
        end
    end
    if isJinqu then
        return true
    else
        return false
    end
end
sgs.ai_skill_playerchosen.jieqizhi = function(self, targets)
    targets = sgs.QList2Table(targets)
    local maybeResult1 = {}
    for _, p in pairs(targets) do
        if p:objectName() == self.player:objectName() and not self.player:isNude() then
            return p
        end
        if p:getTreasure() and not self.player:isFriendWith(p) and not p:hasSkills(sgs.lose_equip_skill) then
            table.insert(maybeResult1, p)
        elseif p:getArmor() and not self.player:isFriendWith(p) and not p:hasSkills(sgs.lose_equip_skill) then
            if p:getArmor():objectName() == "PeaceSpell" and p:getHp() <= 1 then continue end
            table.insert(maybeResult1, p)
        elseif p:getOffensiveHorse() and not self.player:isFriendWith(p) and not p:hasSkills(sgs.lose_equip_skill) then
            table.insert(maybeResult1, p)
        end
    end
    if #maybeResult1 > 0 then
        return maybeResult1[1]
    end
    return ""
end
sgs.ai_skill_cardchosen.jieqizhi = function(self, who, flags, method, disable_list)
    if who:objectName() == self.player:objectName() then
        local cards = self.player:getCards("he")
        cards = sgs.QList2Table(cards)
        self:sortByUseValue(cards)
        return cards[1]
    end
    if who:getTreasure() and not self.player:isFriendWith(who) and not who:hasSkills(sgs.lose_equip_skill) then
        return who:getTreasure():getId()
    elseif who:getArmor() and not self.player:isFriendWith(who) and not who:hasSkills(sgs.lose_equip_skill) then
        if who:getArmor():objectName() ~= "PeaceSpell" or (who:getArmor():objectName() == "PeaceSpell" and who:getHp() > 1) then 
            return who:getArmor():getId() 
        end
    elseif who:getOffensiveHorse() and not self.player:isFriendWith(who) and not who:hasSkills(sgs.lose_equip_skill) then
        return who:getOffensiveHorse():getId()
    end
    return self:askForCardChosen(who, flags, "jieqizhi", method, disable_list)
end

--颜良＆文丑
sgs.ai_skill_invoke.jieshuangxiong = function(self, data)
	if self.player:isSkipped(sgs.Player_Play) or (self.player:getHp() < 2 and not (self:getCardsNum("Slash") > 1 and self.player:getHandcardNum() >= 3)) or #self.enemies == 0 then
		return false
	end
	if self.player:hasSkill("luanji") then
		local dummy_use = { isDummy = true }
		local archeryattack = sgs.cloneCard("archery_attack")
		self:useTrickCard(archeryattack, dummy_use)
		if self.player:getHandcardNum() >= 5 and dummy_use.card then
			return false
		end
	end
	if not self:willShowForAttack() and self.player:getHandcardNum() < 5 then return false end

	local duel = sgs.cloneCard("duel")

	local dummy_use = { isDummy = true }
	self:useTrickCard(duel, dummy_use)
	
	if (self.player:getHandcardNum() >= 3 and dummy_use.card) and not self.player:isCardLimited(duel, sgs.Card_MethodUse) then
		return true
	end
	return false
end

sgs.ai_skill_askforag.jieshuangxiong = function(self, card_ids)
    local cards = sgs.QList2Table(self.player:getCards("h"))
    local black = 0
    local red = 0
    for _, card in pairs(cards) do
        --if sgs.Sanguosha:getCard(card):isBlack() then
        if card:isBlack() then
            black = black + 1
        else
            red = red + 1
        end
    end
    local card1 = sgs.Sanguosha:getCard(card_ids[1])
    local card2 = sgs.Sanguosha:getCard(card_ids[2])
    if black >= red then
        if card1:isRed() then
            return card1:getId()
        elseif card2:isRed() then
            return card2:getId()
        else
            if self:getUsePriority(card1) < self:getUsePriority(card2) then
                return card1:getId()
            else
                return card2:getId()
            end
        end
    else
        if card1:isBlack() then
            return card1:getId()
        elseif card2:isBlack() then
            return card2:getId()
        else
            if self:getUsePriority(card1) < self:getUsePriority(card2) then
                return card1:getId()
            else
                return card2:getId()
            end
        end
    end
end

sgs.ai_cardneed.jieshuangxiong = function(to, card, self)
	return not self:willSkipDrawPhase(to)
end

sgs.ai_view_as.jieshuangxiong = function(card, player, card_place)
    local suit = card:getSuitString()
	local number = card:getNumberString()
	local card_id = card:getEffectiveId()
    if card_place == sgs.Player_PlaceHand or player:getHandPile():contains(card_id) then
        if not player:hasFlag("jieshuangxiong_Black") and not player:hasFlag("jieshuangxiong_Red") then return nil end
        local black_mark = player:hasFlag("jieshuangxiong_Red")
        local red_mark = player:hasFlag("jieshuangxiong_Black")

        local cards = {}
        for _, id in sgs.qlist(player:getHandPile()) do
            table.insert(cards, sgs.Sanguosha:getCard(id))
        end
        --self:sortByUseValue(cards, true)

        local c
        for _, acard in ipairs(cards) do
            if (acard:isRed() and red_mark) or (acard:isBlack() and black_mark) then
                c = acard
                break
            end
        end
        if not c then return nil end
        suit = c:getSuitString()
        number = c:getNumberString()
        card_id = c:getEffectiveId()
        return ("duel:jieshuangxiong[%s:%s]=%d&%s"):format(suit, number, card_id, "jieshuangxiong")
    end
end

local jieshuangxiong_skill = {}
jieshuangxiong_skill.name = "jieshuangxiong"
table.insert(sgs.ai_skills, jieshuangxiong_skill)
jieshuangxiong_skill.getTurnUseCard = function(self)
	if not self.player:hasFlag("jieshuangxiong_Black") and not self.player:hasFlag("jieshuangxiong_Red") then return nil end
	local black_mark = self.player:hasFlag("jieshuangxiong_Red")
	local red_mark = self.player:hasFlag("jieshuangxiong_Black")

	local cards = {}
	for _, c in sgs.qlist(self.player:getCards("h")) do
		table.insert(cards, c)
	end
	self:sortByUseValue(cards, true)

	local card
	for _, acard in ipairs(cards) do
		if (acard:isRed() and red_mark) or (acard:isBlack() and black_mark) then
			card = acard
			break
		end
	end
    if not card then return nil end
	local suit = card:getSuitString()
	local number = card:getNumberString()
	local card_id = card:getEffectiveId()
	local card_str = ("duel:jieshuangxiong[%s:%s]=%d&%s"):format(suit, number, card_id, "jieshuangxiong")
	local skillcard = sgs.Card_Parse(card_str)
	assert(skillcard)
	return skillcard
end

--骆统
sgs.ai_skill_invoke.luaqinzheng = function(self, data)
    return true
end
sgs.ai_skill_playerchosen.luaqinzheng = function(self, targets)
    local effectslash, best_target, target, throw_weapon
	local defense = 6
	local weapon = self.player:getWeapon()
	if weapon and (weapon:isKindOf("Fan") or weapon:isKindOf("QinggangSword")) then
        throw_weapon = true 
    end
    targets = sgs.QList2Table(targets)
    for _, enemy in pairs(targets) do
        if not self:isFriend(enemy) then
            local def = sgs.getDefenseSlash(enemy, self)
            local slash = sgs.cloneCard("slash")
            local eff = self:slashIsEffective(slash, enemy) and sgs.isGoodTarget(enemy, self.enemies, self)

            if not self.player:canSlash(enemy, slash, false) then
            elseif throw_weapon and enemy:hasArmorEffect("Vine") then
                if enemy:getHp() <= 2 and getCardsNum("Jink", enemy, self.player) == 0 then
                    best_target = enemy
                    break
                end
            elseif self:slashProhibit(nil, enemy) then
            elseif eff then
                if enemy:getHp() == 1 and getCardsNum("Jink", enemy, self.player) == 0 then
                    best_target = enemy
                    break
                end
                if def < defense then
                    best_target = enemy
                    defense = def
                end
                target = enemy
            end
        end
	end
    if best_target then return best_target end
    if target then return target end
    return ""
end

--虞翻
sgs.ai_skill_invoke.luazhiyan = function(self, data)
    return true
end
sgs.ai_skill_playerchosen.luazhiyan = function(self, targets)
    targets = sgs.QList2Table(targets)
    --if self.player:getMark("luazongxuan_discard") > 0 then
        self:sort(targets, "hp")
        for _, p in pairs(targets) do
            if self.player:isFriendWith(p) then
                return p
            end
        end
    --[[else
        local friendsByAction = sgs.SPlayerList()
        local room = self.player:getRoom()
        friendsByAction = room:getAlivePlayers()
        room:sortByActionOrder(friendsByAction)
        for _, p in sgs.qlist(friendsByAction) do
            if self.player:isFriendWith(p) and not (self.player:objectName() == p:objectName() and self.player:getHp() > 2) then
                return p
            end
        end
        for _, p in sgs.qlist(friendsByAction) do
            if self:isFriend(p) and not (self.player:objectName() == p:objectName() and self.player:getHp() > 2) then
                return p
            end
        end
    end]]
    for _, p in pairs(targets) do
        if self.player:isFriendWith(p) then
            return p
        end
    end
    return nil
end

--曹植
sgs.ai_skill_invoke.lualuoying = function(self, data)
    return true
end
local luajiushi_skill = {}
luajiushi_skill.name = "luajiushi"
table.insert(sgs.ai_skills, luajiushi_skill)
luajiushi_skill.getTurnUseCard = function(self)
    if self.player:hasUsed("#luajiushi") then return false end
    if not self.player:hasShownAllGenerals() or not sgs.Analeptic_IsAvailable(self.player) then return false end
    if self:getCardsNum("Slash") == 0 then return false end
    local str = "analeptic:luajiushi[no_suit:0]=.&luajiushi"
    assert(sgs.Card_Parse(str))
    return sgs.Card_Parse(str)
end
sgs.ai_use_priority.luajiushiCard = 6

sgs.ai_cardsview.luajiushi = function(self, class_name, player)
	if class_name == "Analeptic" then
		if player:hasShownSkill("luajiushi") and player:hasShownAllGenerals() and sgs.Analeptic_IsAvailable(player) then
			return ("analeptic:luajiushi[no_suit:0]=.&luajiushi")
		end
	end
    return
end

--王凌
sgs.ai_skill_invoke.luamibei = function(self, data)
	return true
end
sgs.ai_skill_playerchosen.luamibei = function(self, targets)
    targets = sgs.QList2Table(targets)
    for _, p in ipairs(targets) do
        if self.player:isFriendWith(p) then
            return p
        end
    end
    for _, p in ipairs(targets) do
        if self:isFriend(p) then
            return p
        end
    end
    return targets[1]
end
sgs.ai_skill_choice["startcommand_luamibei"] = function(self, choices)
    Global_room:writeToConsole(choices)
    choices = choices:split("+")
    local commands_toEnemy = {"command2", "command3", "command6", "command4", "command1", "command5"}--索引大小代表优先级，注意不是原顺序
    local commands_toFriend = {"command5", "command4", "command3", "command6", "command2", "command1"}
    local current = self.room:getCurrent()
    if self.player:isFriendWith(current) or self:isFriend(current) then
        local command_value1 = table.indexOf(commands_toFriend,choices[1])
        local command_value2 = table.indexOf(commands_toFriend,choices[2])
        local index = math.max(command_value1,command_value2)
        return commands_toFriend[index]
    else
        local command_value1 = table.indexOf(commands_toEnemy,choices[1])
        local command_value2 = table.indexOf(commands_toEnemy,choices[2])
        local index = math.max(command_value1,command_value2)
        return commands_toEnemy[index]
    end
end
sgs.ai_skill_choice["docommand_luamibei"] = function(self, choices, data)
    local source = data:toPlayer()
    local index = self.player:getMark("command_index")
    local is_friend = self:isFriend(source)
    local count = 0
    if self.player:getHandcardNum() <= 1 and not self.player:hasSkills("qiaobian|qiaobian_egf") then
        if self:willSkipPlayPhase() then
            if index == 2 or index == 4 or (index == 1 and is_friend) then --被乐，只执行打一、摸一和驳言军令
                return "yes"
            else
                return "no"
            end
        elseif self:willSkipDrawPhase() then
            if index == 2 or (index == 1 and is_friend) then --只被兵，只执行打一、摸一，体流看血量和手牌数
                return "yes"
            elseif index == 3 then
                if self.player:getHp() > 1 and (source:getHandcardNum() - self.player:getHandcardNum() >= 2) then
                    return "yes"
                else
                    return "no"
                end
            end
        elseif index == 3 then
            if self.player:getHp() > 1 and (source:getHandcardNum() - self.player:getHandcardNum() >= 2) then
                return "yes"
            else
                return "no"
            end
        end
    end

    if index == 1 and is_friend then
        return "yes" 
    end
    if index == 2 and is_friend then
        return "yes"
    end
    if index == 3 or (self.player:hasSkill("hongfa") and not self.player:getPile("heavenly_army"):isEmpty()) then
        return "yes"
    end
    if index == 4 then
        if self.player:getMark("command4_effect") > 0 then
            return "yes"
        end
    end
    if index == 5 then
        if not self.player:faceUp() then
            return "yes"
        end
        if self.player:hasSkill("jushou") and self.player:getPhase() <= sgs.Player_Finish and getKingdoms() > 2 then
            return "yes"
        end
    end
    if index == 6 and self.player:getEquips():length() < 3 then
        return "yes"
    end
    return "no"
end
sgs.ai_skill_playerchosen["command_luamibei"] = sgs.ai_skill_playerchosen.damage
sgs.ai_cardshow.luamibei = function(self, requestor)
    for _, c in sgs.qlist(self.player:getHandcards()) do
        if c:isKindOf("Slash") or c:isKindOf("SavageAssault") or c:isKindOf("ArcheryAttack") then
            return c:getEffectiveId()
        elseif c:isKindOf("BurningCamps") and not self.player:isFriendWith(self.player:getNextAlive()) then
            return c:getEffectiveId()
        elseif c:isKindOf("Duel") then
            return c:getEffectiveId()
        elseif c:isKindOf("AwaitExhausted") then
            return c:getEffectiveId()
        elseif c:isKindOf("Snatch") or c:isKindOf("Dismantlement") then
            return c:getEffectiveId()
        elseif c:isKindOf("Analeptic") then
            return c:getEffectiveId()
        end
    end
    for _, c in sgs.qlist(self.player:getHandcards()) do
        if not c:isKindOf("IronChain") and not c:isKindOf("FightTogether") then
            return c:getEffectiveId()
        end
    end
    return self:askForCardShow("luamibei")
end
sgs.ai_skill_discard.luamibei = sgs.ai_skill_discard.qiaobian

--沮授
sgs.ai_skill_invoke.luaxuyuan = function(self, data)
    return true
end
sgs.ai_skill_choice["luaxuyuan_choice"] = function(self, choices, data)
    local current = self.room:getCurrent()
    if self.player:isFriendWith(current) and not self.player:isNude() then
        if current:hasShownSkills("yongsi|fenglve|shenwei|zhuidu") then
            return "luaxuyuan_both"
        elseif current:hasShownSkills("lijian|guowu") then
            return "luaxuyuan_play"
        end
    end
    return "luaxuyuan_draw"
end

sgs.ai_skill_invoke.luashibei = function(self, data)
    local damage = data:toDamage()
    local from = damage.from
    local equipcards_from = nil
    local equipcards_self = self.player:getCards("he")
    local hasHorse_self, hasHorse_from = false, false
    if from then
        equipcards_from = from:getCards("e")
        for _, card in sgs.qlist(equipcards_from) do
            if card:isKindOf("OffensiveHorse") or card:isKindOf("DefensiveHorse")  or card:isKindOf("SixDragons") then
                hasHorse_from = true
                break
            end
        end
    end
    for _, card in sgs.qlist(equipcards_self) do
        if card:isKindOf("OffensiveHorse") or card:isKindOf("DefensiveHorse")  or card:isKindOf("SixDragons") then
            hasHorse_self = true
            break
        end
    end
    if hasHorse_self and self.player:getLostHp() > 0 then
        return true
    elseif hasHorse_from and (from and from:objectName() ~= self.player:objectName() and not from:hasShownSkills(sgs.lose_equip_skill) or (from:hasShownSkill("xiaoji") and 
    from:getPhase() ~= sgs.Player_NotActive)) then
        return true
    end
    return false
end
sgs.ai_skill_choice.luashibei = function(self, choices, data)
    local from = data:toPlayer()
    local equipcards_from = from:getCards("e")
    local equipcards_self = self.player:getCards("he")
    local hasHorse_self = false
    local hasHorse_from = false
    for _, card in sgs.qlist(equipcards_self) do
        if card:isKindOf("OffensiveHorse") or card:isKindOf("DefensiveHorse")  or card:isKindOf("SixDragons") then
            hasHorse_self = true
            self.luashibeiCard1 = card:getId()
            break
        end
    end
    for _, card in sgs.qlist(equipcards_from) do
        if card:isKindOf("OffensiveHorse") or card:isKindOf("DefensiveHorse")  or card:isKindOf("SixDragons") then
            hasHorse_from = true
            self.luashibeiCard2 = card:getId()
            break
        end
    end
    if self.player:getHp() == 1 and hasHorse_self then
        return "luashibei_discard"
    elseif hasHorse_from and not from:hasShownSkill("xuanlue") and not (from:hasShownSkill("xiaoji") and from:getPhase() == 
    sgs.Player_NotActive) then
        return "luashibei_get"
    elseif hasHorse_self then
        return "luashibei_discard"
    end
    return ""
end
sgs.ai_skill_cardchosen.luashibei = function(self, who, flags, method, disable_list)
    for _, card in sgs.qlist(who:getCards("e")) do
        if card:isKindOf("OffensiveHorse") or card:isKindOf("DefensiveHorse")  or card:isKindOf("SixDragons") then
            return card:getId()
        end
    end
    return ""
end
sgs.ai_skill_use["@@luashibeiVS"] = function(self, prompt)
    for _, card in sgs.qlist(self.player:getCards("he")) do
        if card:isKindOf("OffensiveHorse") or card:isKindOf("DefensiveHorse")  or card:isKindOf("SixDragons") then
            return "#luashibeiCard:" .. card:getId() .. ":&luashibei"
        end
    end
    return "."
end

--皇甫嵩
local luafenyue_skill = {}
luafenyue_skill.name = "luafenyue"
table.insert(sgs.ai_skills, luafenyue_skill)
luafenyue_skill.getTurnUseCard = function(self, inclusive)
    local x = getKingdoms(self.player, false)
    if self.player:hasFlag("luafenyue_fail") or self.player:isKongcheng() or self.player:usedTimes("ViewAsSkill_luafenyueCard") 
    >= x then return false end
    return sgs.Card_Parse("#luafenyueCard:.:&luafenyue")
end

sgs.ai_skill_use_func["#luafenyueCard"] = function(card, use, self)
    for _, enemy in pairs(self.enemies) do
        if not enemy:isKongcheng() and not enemy:isRemoved() and not enemy:hasArmorEffect("PeaceSpell") then
            if not (enemy:hasShownSkill("liuli") and enemy:hasShownSkill("xuanlue|xiaoji")) or not enemy:hasShownSkill("xiangle") then
                if enemy:getHp() <= 2 and enemy:getHandcardNum() <= 4 then
                    use.card = card
                    if use.to then
                        use.to:append(enemy)
                        break
                    end
                elseif self:getOverflow() > 1 then
                    use.card = card
                    if use.to then
                        use.to:append(enemy)
                        break
                    end
                end
            end
        end
    end
end
sgs.ai_skill_choice.luafenyue = function(self, choices, data)
    local pd = data:toPlayer()
    if pd then
        if pd:getCards("h"):length() <= 2 then
            if pd:getMark("##boyan") <= 0 then
                local jiangwaifeiyi = sgs.findPlayerByShownSkillName("shoucheng")
                if jiangwaifeiyi and pd:isFriendWith(jiangwaifeiyi) then
                    return "luafenyue_boyan"
                end
                return "luafenyue_slash"
            end
        else
            if pd:getMark("##boyan") <= 0 then
                return "luafenyue_boyan"
            end
        end
        return "luafenyue_slash"
    end
    return "luafenyue_slash"
end
sgs.ai_use_priority.luafenyueCard = 8.2

--吴班
sgs.ai_skill_invoke.luajintao = function(self, data)
    local cards = sgs.QList2Table(self.player:getCards("he"))
    local slash = sgs.cloneCard("slash")
    self:sort(self.enemies, "hp")
    for _, enemy in pairs(self.enemies) do
        if self.player:distanceTo(enemy) > 0 and #cards >= self.player:distanceTo(enemy) and self:slashIsEffective(slash, enemy) and
        not enemy:hasShownSkills("jianxiong") then
            if enemy:getArmor() and enemy:getArmor():objectName() == "Vine" then
                if self.player:getWeapon() and (self.player:getWeapon():objectName() == "Fan" or 
                self.player:getWeapon():objectName() == "QinggangSword") then
                    return true
                elseif #self.enemies == 1 then
                    return false
                end
            end
        end
    end
    return true
end
sgs.ai_skill_use["@@luajintaoVS"] = function(self, prompt)
    local cards = self.player:getCards("he")
	cards = sgs.QList2Table(cards)
    self:sortByUseValue(cards, true)
    self:sort(self.enemies, "hp")
    local target, sec_target, throw_weapon
    local weapon = self.player:getWeapon()
	if weapon and (weapon:isKindOf("Fan") or weapon:isKindOf("QinggangSword")) then 
        throw_weapon = true 
    end
    for _, p in ipairs(self.enemies) do
        if self:damageIsEffective(p, nil, self.player) and not self:needDamagedEffects(p, self.player) and
        not self:needToLoseHp(p, self.player) and self.player:distanceTo(p) > 0 and #cards >= self.player:distanceTo(p) then
            if (p:hasArmorEffect("Vine") and throw_weapon) or not p:hasArmorEffect("Vine") then
                if (p:hasShownSkill("mingshi") and not self.player:hasShownAllGenerals()) or (p:hasShownSkill("yuanyu") and not
                self.player:inMyAttackRange(p)) or (p:hasShownSkill("jianxiong") and self.player:distanceTo(p) > 1) then continue end
                if p:getHp() == 1 and self:isWeak(p) then
                    target = p
                    break
                end
                if p:getHp() == 2 and self:isWeak(p) then
                    sec_target = p
                    break
                end
            end
        end
    end
    if not target then
        if sec_target then
            local jintaoCard = {}
            for i = 1, self.player:distanceTo(sec_target) do
                if not (self.player:isBigKingdomPlayer() and cards[i]:isKindOf("ThreatenEmperor")) and not (
                self.player:hasTreasure("siming") and cards[i]:isKindOf("siming")) then
                    table.insert(jintaoCard, cards[i]:getId())
                end
            end
            return "#luajintaoCard:" .. table.concat(jintaoCard, "+") .. ":&luajintao->" .. sec_target:objectName()
        end
        for _, p in ipairs(self.enemies) do
            if self:damageIsEffective(p, nil, self.player) and not self:needDamagedEffects(p, self.player) and
            not self:needToLoseHp(p, self.player) and self.player:distanceTo(p) > 0 and #cards >= self.player:distanceTo(p) then
                if (p:hasArmorEffect("Vine") and throw_weapon) or not p:hasArmorEffect("Vine") then
                    local jintaoCard = {}
                    for i = 1, self.player:distanceTo(p) do
                        if not (self.player:isBigKingdomPlayer() and cards[i]:isKindOf("ThreatenEmperor")) and not (
                self.player:hasTreasure("siming") and cards[i]:isKindOf("siming")) then
                            table.insert(jintaoCard, cards[i]:getId())
                        end
                    end
                    return "#luajintaoCard:" .. table.concat(jintaoCard, "+") .. ":&luajintao->" .. p:objectName()
                end
            end
        end
    else
        if (target:hasArmorEffect("Vine") and throw_weapon) or not target:hasArmorEffect("Vine") then
            local jintaoCard = {}
            for i = 1, self.player:distanceTo(target) do
                if not (self.player:isBigKingdomPlayer() and cards[i]:isKindOf("ThreatenEmperor")) and not (
                self.player:hasTreasure("siming") and cards[i]:isKindOf("siming")) then
                    table.insert(jintaoCard, cards[i]:getId())
                end
            end
            return "#luajintaoCard:" .. table.concat(jintaoCard, "+") .. ":&luajintao->" .. target:objectName()
        end
    end
    return ""
end

--陈宫
sgs.ai_skill_invoke.luachengxu = function(self, data)
    if self.player:hasFlag("luachengxu2slash") then
        local target = self.player:getTag("luachengxu2slash"):toPlayer()
        if not self:isFriend(target) and self:damageIsEffective(target, nil, self.player) then
            local canliuli = false
            for _, p in sgs.qlist(self.room:getOtherPlayers(self.player)) do
                if p:getMark("@companion") > 0 and p:isFriendWith(target) then
                    local current = self.room:getCurrent()
                    if current:hasShownSkill("wansha") and p ~= target then
                        return true
                    end
                    return false
                end
                if target:hasShownSkill("liuli") and self:canLiuli(target, p) and self.player:isFriendWith(p) then
                    canliuli = true
                end
            end
            if canliuli then return false end
            if target:hasShownSkill("jiebuqu") and target:getPile("scars"):length() <= 4 then 
                if self.player:hasSkill("mingshi") and not target:hasShownAllGenerals() then
                    return true
                end
                if self.player:hasArmorEffect("Vine") then
                    if target:getWeapon() and (target:getWeapon():objectName() == "Fan" or 
                    target:getWeapon():objectName() == "QinggangSword") then
                        return false
                    else
                        return true
                    end
                end
                return false
            elseif target:getMark("@jizhao") > 0 or target:getMark("@nirvana") > 0 then
                return false
            end
            if target:hasArmorEffect("Vine") then
                if self.player:getWeapon() and (self.player:getWeapon():objectName() == "Fan" or 
                self.player:getWeapon():objectName() == "QinggangSword") then
                    return true
                else
                    return false
                end
            elseif target:hasArmorEffect("Breastplate") then
                if self.player:getWeapon() and self.player:getWeapon():objectName() == "QinggangSword" then
                    return true
                else
                    return false
                end
            end
            return true
        end
    elseif self.player:hasFlag("luachengxu2discard") then
        local target = self.player:getTag("luachengxu2discard"):toPlayer()
        local jiangwaifeiyi = sgs.findPlayerByShownSkillName("shoucheng")
        if not self:isFriend(target) and target:inMyAttackRange(self.player) then
            if target:getMark("@firstshow") > 0 and target:getPhase() <= sgs.Player_Play then
                return false
            elseif jiangwaifeiyi and target:isFriendWith(jiangwaifeiyi) and target:getPhase() == sgs.Player_NotActive then
                if (target:getArmor() or target:getTreasure() or target:getOffensiveHorse()) and not 
                target:hasSkills(sgs.lose_equip_skill) then
                    return true
                else
                    return false
                end
            else
                return true
            end
        end
    end
    return false
end
sgs.ai_skill_choice.luachengxu = function(self, choices, data)
    local target = data:toPlayer()
    if (self.player:isFriendWith(target) or self.player:willBeFriendWith(target)) and not (target:hasShownSkill("leiji") and 
    (target:getHandcardNum() > 3 or target:hasArmorEffect("EightDiagram"))) then return "no" end
    if not self:isFriend(target) and target:hasShownSkill("leiji") and (target:getHandcardNum() > 3 or 
    target:hasArmorEffect("EightDiagram")) then return "no" end
	return "yes"
end
sgs.ai_skill_invoke.luazhichi = function(self, data)
    return true
end
--sgs.ai_skill_cardchosen.luachengxu = sgs.ai_skill_cardchosen.jieqizhi

--董允
sgs.ai_skill_playerchosen.luabingzheng = function(self, targets)
    if self.player:hasShownSkill("kongcheng") and self.player:getHandcardNum() == 1 and self.player:getHp() > 1 then
        for _, p in pairs(targets) do
            if p:objectName() == self.player:objectName() then
                self.luabingzhengchoice = "luabingzhengDiscard"
                return p
            end
        end
    end
    self.room:sortByActionOrder(targets)
    targets = sgs.QList2Table(targets)
    for _, p in pairs(targets) do
        if self.player:isFriendWith(p) and p:getHandcardNum() + 1 == p:getHp() and not self:needKongcheng(p) then
            self.luabingzhengchoice = "luabingzhengDraw"
            return p
        end
    end
    for _, p in pairs(targets) do
        if self.player:isFriendWith(p) and not self:needKongcheng(p) and p:objectName() ~= self.player:objectName() then
            self.luabingzhengchoice = "luabingzhengDraw"
            return p
        end
    end
    for _, p in pairs(targets) do
        if not self:isFriend(p) and p:getHandcardNum() - 1 == p:getHp() and not p:hasShownSkill("lirang") then
            self.luabingzhengchoice = "luabingzhengDiscard"
            return p
        end
    end
    for _, p in pairs(targets) do
        if self:isFriend(p) and p:getHandcardNum() + 1 == p:getHp() and not self:needKongcheng(p) then
            self.luabingzhengchoice = "luabingzhengDraw"
            return p
        end
    end
    for _, p in pairs(targets) do
        if self.player:isFriendWith(p) and self.player:objectName() == p:objectName() and not self:needKongcheng(p) then
            self.luabingzhengchoice = "luabingzhengDraw"
            return p
        end
        if not self:isFriend(p) and p:getHandcardNum() < p:getHp() and not self:needKongcheng(p) and not p:isKongcheng()
        and not p:hasShownSkill("lirang") then
            self.luabingzhengchoice = "luabingzhengDiscard"
            return p
        end
        if self:isFriend(p) and not self:needKongcheng(p) then
            self.luabingzhengchoice = "luabingzhengDraw"
            return p
        end
        if not self:isFriend(p) and not self:needKongcheng(p) and not p:isKongcheng() and not p:hasShownSkill("lirang") then
            self.luabingzhengchoice = "luabingzhengDiscard"
            return p
        end
    end
    return ""
end

sgs.ai_skill_choice.luabingzheng = function(self, choices, data)
    local target = self.player:getTag("BingzhengTarget"):toPlayer()
    if self.luabingzhengchoice then return self.luabingzhengchoice end
    if self:isFriend(target) then
        return "luabingzhengDraw"
    else
        return "luabingzhengDiscard"
    end
end
sgs.ai_skill_exchange["luabingzheng_give"] = function(self, pattern, max_num, min_num, expand_pile)
    local hecards = sgs.QList2Table(self.player:getCards("he"))
    local hcards = sgs.QList2Table(self.player:getCards("h"))
    local ecards = sgs.QList2Table(self.player:getCards("e"))
    local target = self.player:getTag("BingzhengTarget"):toPlayer()
    if self:isFriend(target) then
        if target:hasShownSkill("jizhi") then
            for _, c in pairs(hcards) do
                if c:getTypeId() == sgs.Card_TypeTrick and not (c:isKindOf("Lightning") or c:isKindOf("ImperialOrder")) then
                    return c:getEffectiveId()
                end
            end
        elseif target:hasShownSkills("paoxiao|kuangcai|tieqi|qianxi") then
            if self:getCardsNum("Slash") > 0 then
                for _, c in pairs(hcards) do
                    if c:isKindOf("Slash") then
                        return c:getEffectiveId()
                    end
                end
            end
        elseif target:hasShownSkill("mumeng") then
            for _, c in pairs(hcards) do
                if c:getSuit() == sgs.suit_heart then
                    return c:getEffectiveId()
                end
            end
        elseif target:hasShownSkill("kanpo") then
            for _, c in pairs(hcards) do
                if c:isBlack() then
                    return c:getEffectiveId()
                end
            end
        end
    end
    return {}
end
sgs.ai_skill_invoke.luasheyan = function(self, data)
    local use = data:toCardUse()
    assert(use)
    local card = use.card
    local from = use.from
    if not card or not from then
		Global_room:writeToConsole("sheyan:"..tostring("nil"))
		return false
	end
    local yuanshu = sgs.findPlayerByShownSkillName("weidi")
    local is_friendwith = self.player:isFriendWith(from)
    local is_friend = self:isFriend(from)
    local tos = sgs.QList2Table(use.to)
    local playersByAction = sgs.SPlayerList()
	local room = self.player:getRoom()

	playersByAction = room:getAlivePlayers()
	room:sortByActionOrder(playersByAction)

    if card:isKindOf("ExNihilo") then
        if #tos > 1 then
            for _, p in pairs(tos) do
                if not self:isFriend(p) then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
        end
        for _, p in sgs.qlist(playersByAction) do
            if self.player:isFriendWith(p) and self.player:objectName() ~= p:objectName() and not use.to:contains(p) and 
            not self:needKongcheng(p) then
                self.luasheyanchooseplayer = p
                return true
            end
        end
        for _, p in sgs.qlist(playersByAction) do
            if self:isFriend(p) and self.player:objectName() ~= p:objectName() and not use.to:contains(p) and 
            not self:needKongcheng(p) then
                self.luasheyanchooseplayer = p
                return true
            end
        end
    elseif card:isKindOf("ArcheryAttack") or card:isKindOf("SavageAssault") or card:isKindOf("BurningCamps") then
        self:sort(tos, "hp")
        if #tos > 1 then
            for _, p in ipairs(tos) do
                if self.player:isFriendWith(p) and self:aoeIsEffective(card, p, from) then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
            for _, p in ipairs(tos) do
                if self:isFriend(p) and self:aoeIsEffective(card, p, from) then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
        end
    elseif card:isKindOf("GodSalvation") then
        if #tos > 1 then
            self:sort(tos, "hp")
            for _, p in ipairs(tos) do
                if self:isEnemy(p) and self:trickIsEffective(card, p, from) then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
            for _, p in ipairs(tos) do
                if not self:isFriend(p) and self:trickIsEffective(card, p, from) then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
        end
    elseif card:isKindOf("AmazingGrace") then
        self:sort(tos, "handcard")
        for _, p in ipairs(tos) do
            if self:isEnemy(p) and self:trickIsEffective(card, p, from) then
                self.luasheyanchooseplayer = p
                return true
            end
        end
        for _, p in ipairs(tos) do
            if not self:isFriend(p) and self:trickIsEffective(card, p, from) then
                self.luasheyanchooseplayer = p
                return true
            end
        end
    elseif card:isKindOf("AwaitExhausted") then
        if is_friendwith then
            return false
        elseif #tos > 1 then
            self:sort(tos, "handcard")
            self.luasheyanchooseplayer = tos[1]
            return true
        end
    elseif card:isKindOf("IronChain") then
        self:sort(tos, "defenseSlash")
        if #tos > 1 then
            for _, p in ipairs(tos) do
                if self.player:isFriendWith(p) and self:trickIsEffective(card, p, from) and not p:isChained() then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
            for _, p in sgs.qlist(playersByAction) do
                if not table.contains(tos, p) and self.player:isFriendWith(p) and self:trickIsEffective(card, p, from) and p:isChained() then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
            for _, p in sgs.qlist(playersByAction) do
                if not table.contains(tos, p) and not self:isFriend(p) and self:trickIsEffective(card, p, from) and not p:isChained() and 
                p:canBeChainedBy() then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
        else
            for _, p in sgs.qlist(playersByAction) do
                if not table.contains(tos, p) and not self:isFriend(p) and self:trickIsEffective(card, p, from) and not p:isChained() and
                p:canBeChainedBy() then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
        end
    elseif card:isKindOf("FightTogether") then
        self:sort(tos, "defenseSlash")
        if #tos > 1 then
            for _, p in ipairs(tos) do
                if self.player:isFriendWith(p) and self:trickIsEffective(card, p, from) and not p:isChained() then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
            for _, p in ipairs(tos) do
                if not self:isFriend(p) and self:trickIsEffective(card, p, from) and p:isChained() then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
            for _, p in ipairs(tos) do
                if self:isFriend(p) and self:trickIsEffective(card, p, from) and not p:isChained() then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
        end
    elseif card:isKindOf("Duel") then
		self:sort(tos, "hp")
        if #tos > 1 then
            for _, p in ipairs(tos) do
                if self.player:isFriendWith(p) and self:trickIsEffective(card, p, from) then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
            for _, p in ipairs(tos) do
                if self:isFriend(p) and self:trickIsEffective(card, p, from) then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
        end
        for _, p in sgs.qlist(playersByAction) do
            if not table.contains(tos, p) and not self:isFriend(p) and from:objectName() ~= p:objectName() and self:trickIsEffective(card, p, from) then
                self.luasheyanchooseplayer = p
                return true
            end
        end
    elseif card:isKindOf("Snatch") or card:isKindOf("Dismantlement") then
        self:sort(tos, "handcard")
        if is_friend then
            for _, p in sgs.qlist(playersByAction) do
                if not table.contains(tos, p) and self:isFriend(p) and self:trickIsEffective(card, p, from) and not p:getCards("j"):isEmpty() and
                from:objectName() ~= p:objectName() then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
            for _, p in sgs.qlist(playersByAction) do
                if not table.contains(tos, p) and not self:isFriend(p) and self:trickIsEffective(card, p, from) and not p:isNude() and
                from:objectName() ~= p:objectName() and p:getCards("j"):isEmpty() then
                    if p:hasShownSkills(sgs.lose_equip_skill) and p:isKongcheng() then continue end
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
        else
            if #tos > 1 then
                self.luasheyanchooseplayer = self.player
                return true
            else
                for _, p in sgs.qlist(playersByAction) do
                    if not table.contains(tos, p) and p:isFriendWith(from) and self:trickIsEffective(card, p, from) and p:getCards("j"):isEmpty() and
                    not p:isNude() and from:objectName() ~= p:objectName() then
                        if p:hasShownSkills(sgs.lose_equip_skill) and p:isKongcheng() then continue end
                        self.luasheyanchooseplayer = p
                        return true
                    end
                end
                for _, p in sgs.qlist(playersByAction) do
                    if not table.contains(tos, p) and not self:isFriend(p) and self:trickIsEffective(card, p, from) and p:getCards("j"):isEmpty() and
                    not p:isNude() and from:objectName() ~= p:objectName() then
                        if p:hasShownSkills(sgs.lose_equip_skill) and p:isKongcheng() then continue end
                        self.luasheyanchooseplayer = p
                        return true
                    end
                end
            end
        end
    elseif card:isKindOf("Drowning") then
        if #tos > 1 then
            for _, p in pairs(tos) do
                if self.player:objectName() ~= p:objectName() and self.player:isFriendWith(p) and self:isWeak(p) then
                    self.luasheyanchooseplayer = p
                    return true
                end
                self.luasheyanchooseplayer = self.player
                return true
            end
        else
            if not is_friendwith then
                for _, p in sgs.qlist(playersByAction) do
                    if not table.contains(tos, p) and p:isFriendWith(from) and self:trickIsEffective(card, p, from) and
                    p:getEquips() and not p:hasArmorEffect("PeaceSpell") and from:objectName() ~= p:objectName() then
                        if p:hasShownSkills(sgs.lose_equip_skill) and p:getEquips():length() == 1 then continue end
                        self.luasheyanchooseplayer = p
                        return true
                    end
                end
            end
            for _, p in sgs.qlist(playersByAction) do
                if not table.contains(tos, p) and not self:isFriend(p) and self:trickIsEffective(card, p, from) and
                p:getEquips() and not p:hasArmorEffect("PeaceSpell") and from:objectName() ~= p:objectName() then
                    if p:hasShownSkills(sgs.lose_equip_skill) and p:getEquips():length() == 1 then continue end
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
        end
    elseif card:isKindOf("BefriendAttacking") then
        if is_friend then
            for _, p in sgs.qlist(playersByAction) do
                if not table.contains(tos, p) and self.player:isFriendWith(p) and self:trickIsEffective(card, p, from) and not 
                self:needKongcheng(p) and not p:isFriendWith(from) and from:objectName() ~= p:objectName() then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
            for _, p in sgs.qlist(playersByAction) do
                if not table.contains(tos, p) and self:isFriend(p) and self:trickIsEffective(card, p, from) and not 
                self:needKongcheng(p) and not p:isFriendWith(from) and from:objectName() ~= p:objectName() then
                    self.luasheyanchooseplayer = p
                    return true
                end
            end
        else
            if #tos > 1 then
                if yuanshu and self:isEnemy(yuanshu) and yuanshu:getPhase() <= sgs.Player_Play and not yuanshu:hasUsed("WeidiCard") then 
                    self.luasheyanchooseplayer = self.player
                    return true
                end
            end
        end
    elseif card:isKindOf("AllianceFeast") then
        if not is_friend then
            if #tos == 2 then
                if yuanshu and yuanshu:getPhase() <= sgs.Player_Play and not yuanshu:hasUsed("WeidiCard") then
                    self.luasheyanchooseplayer = self.player
                    return true
                end
            else
                if not self:isFriend(from) then
                    self.luasheyanchooseplayer = from
                    return true
                end
            end
        else
            self:sort(tos, "handcard")
            if not self:isFriend(tos[1]) then
                self.luasheyanchooseplayer = tos[1]
                return true
            end
        end
    elseif card:isKindOf("LureTiger") then
        local targets = sgs.QList2Table(playersByAction)
        self:sort(targets, "hp")
        for _, p in pairs(targets) do
            if not table.contains(tos, p) and self.player:isFriendWith(p) and self:trickIsEffective(card, p, from) and 
            from:objectName() ~= p:objectName() then
                self.luasheyanchooseplayer = p
                return true
            end
        end
    end
    return false
end
sgs.ai_skill_playerchosen.luasheyan = function(self, targets)
    if self.luasheyanchooseplayer then return self.luasheyanchooseplayer end
    return ""
end

--陈群
sgs.ai_skill_choice.luafaen = function(self, choices, data)
    local target = data:toPlayer()
    if self.player:isFriendWith(target) then
        local yuanshu = sgs.findPlayerByShownSkillName("weidi")
        if yuanshu and self:isEnemy(yuanshu) and yuanshu:getPhase() <= sgs.Player_Play and not yuanshu:hasUsed("WeidiCard") then 
            return "no"
        end
        return "yes"
    end
    return "no"
end
sgs.ai_skill_invoke.luapindiDamaged = function(self, data)
    if self.player:getMark("#luapindi") >= 3 then return false end
    local damage = data:toDamage()
    assert(damage)
    local hasArmor = false
    if self.player:hasArmorEffect("PeaceSpell") or (self.player:hasArmorEffect("IronArmor") and not self.player:canBeChainedBy()) then
        hasArmor = true
    end
    if damage.nature ~= sgs.DamageStruct_Normal and hasArmor then

    end
    return false
end

--宗预
sgs.ai_skill_invoke.jiechengshang = function(self, data)
    local use = data:toCardUse()
    assert(use)
    --self.luachengshangcard = use.card:getId()
    func = function(cards, use_card) --判断是否有与承赏一样花色和点数的牌
        local suit = use_card:getSuitString()
        local num = use_card:getNumber()
        for _, c in sgs.qlist(cards) do
            if c:getSuitString() == suit and c:getNumber() == num then
                return true
            end
        end
        return false
    end
    for _, p in sgs.qlist(use.to) do
        if self:isEnemy(p) and p:hasShownSkills("jijiu|tianxiang|lixia|beige|zhendu|fudi|liuli|leiji") then
            if not p:isNude() and not (p:getEquips() and p:hasShownSkills(sgs.lose_equip_skill)) and not self:needKongcheng(p) then
                local cards = p:getCards("h")
                if not cards:isEmpty() and not func(cards, use.card) then
                    self.jiechengshangPlayer = p
                    return true
                end
            end
        end
    end
    for _, p in sgs.qlist(use.to) do
        if self:isEnemy(p) then
            if not p:isNude() and not (p:getEquips() and p:hasShownSkills(sgs.lose_equip_skill)) and not self:needKongcheng(p) then
                local cards = p:getCards("h")
                if not cards:isEmpty() and not func(cards, use.card) then
                    self.jiechengshangPlayer = p
                    return true
                end
            end
        end
    end
    for _, p in sgs.qlist(use.to) do
        if not self.player:isFriendWith(p) then
            if not p:isNude() and not (p:getEquips() and p:hasShownSkills(sgs.lose_equip_skill)) and not self:needKongcheng(p) then
                local cards = p:getCards("h")
                if not cards:isEmpty() and not func(cards, use.card) then
                    self.jiechengshangPlayer = p
                    return true
                end
            end
        end
    end
    for _, p in sgs.qlist(use.to) do
        if self.player:isFriendWith(p) then
            if (p:getArmor():objectName() == "SilverLion" and p:getLostHp() > 0) or (p:getTreasure() and p:getTreasure():objectName() ==
            "LuminousPearl") then
                self.jiechengshangPlayer = p
                return true
            end
        end
    end
    return false
end
sgs.ai_skill_playerchosen.jiechengshang = function(self, targets)
    if self.jiechengshangPlayer then return self.jiechengshangPlayer end
    return ""
end
sgs.ai_skill_exchange.jiechengshang = function(self, pattern, max_num, min_num, expand_pile)
    local target = sgs.findPlayerByShownSkillName("jiechengshang")
	if not target then return {} end
    local card_id = self.player:getMark("jiechengshangCardId") - 1
    local card
    if card_id >= 0 then
        card = sgs.Sanguosha:getCard(card_id)
    else
        card = sgs.Sanguosha:cloneCard("slash", sgs.Card_NoSuit, -1)
    end
    local hecard = sgs.QList2Table(self.player:getCards("he"))
    if not self.player:isFriendWith(target) then
        for _, c in pairs(hecard) do
            if c:getSuitString() == card:getSuitString() and c:getNumber() == card:getNumber() then
                return c:getEffectiveId()
            end
        end
    else
        self.room:sortByUseValue(hecard)
        for _, c in pairs(hecard) do
            if c:isKindOf("SilverLion") or c:isKindOf("LuminousPearl") then
                return c:getEffectiveId()
            end
        end
        return hecard[1]:getEffectiveId()
    end
    if not self.player:isFriendWith(target) then
        self:sortByKeepValue(hecard)
        return hecard[1]:getEffectiveId()
    end
    return hecard[1]:getEffectiveId()
end

--曹纯
sgs.ai_skill_invoke.luadurui = function(self, data)
    for _, p in sgs.qlist(self.room:getOtherPlayers(self.player)) do
        if self.player:canSlash(p, true) and not self.player:isFriendWith(p) then
            return true
        end
    end
    return false
end
sgs.ai_skill_playerchosen.luadurui = function(self, targets)
    self.room:sortByActionOrder(targets)
    targets = sgs.QList2Table(targets)
    if not self.player:hasFlag("luaduruiNoOnly") and self.player:getTag("luaduruiOnlyDamage") and 
    self.player:getTag("luaduruiOnlyDamage"):toPlayer() then
        local target = self.player:getTag("luaduruiOnlyDamage"):toPlayer()
        local slash = sgs.cloneCard("slash")
        if not self.player:isFriendWith(target) and self:slashIsEffective(slash, target) and 
        self.player:canSlash(target, true) then
            return p
        end
    end
    --照搬luaqinzheng的逻辑
    local effectslash, best_target, target, throw_weapon
	local defense = 6
	local weapon = self.player:getWeapon()
	if weapon and (weapon:isKindOf("Fan") or weapon:isKindOf("QinggangSword")) then 
        throw_weapon = true 
    end
    for _, enemy in pairs(targets) do
        if not self:isFriend(enemy) then
            local def = sgs.getDefenseSlash(enemy, self)
            local slash = sgs.cloneCard("slash")
            local eff = self:slashIsEffective(slash, enemy) and sgs.isGoodTarget(enemy, self.enemies, self)

            if not self.player:canSlash(enemy, slash, false) then
            elseif throw_weapon and enemy:hasArmorEffect("Vine") then
                if enemy:getHp() <= 2 and getCardsNum("Jink", enemy, self.player) == 0 then
                    best_target = enemy
                    break
                end
            elseif self:slashProhibit(nil, enemy) then
            elseif eff then
                if enemy:getHp() == 1 and getCardsNum("Jink", enemy, self.player) == 0 then
                    best_target = enemy
                    break
                end
                if def < defense then
                    best_target = enemy
                    defense = def
                end
                target = enemy
            end
        end
	end
    if best_target then return best_target end
    if target then return target end
    return ""
end

--李通
sgs.ai_skill_invoke.luatuifeng = function(self, data)
    local hecard = self.player:getCards("he")
    for _, card in sgs.qlist(hecard) do
        if not card:isKindOf("Peach") and not card:isKindOf("Armor") then
            return true
        end
    end
end
sgs.ai_skill_playerchosen.luatuifeng = sgs.ai_skill_playerchosen.qiaobian_play

sgs.ai_skill_transfercardchosen.luatuifeng = sgs.ai_skill_transfercardchosen.qiaobian_play

--君·刘禅
sgs.ai_skill_choice.luayanxi_death = function(self, choices, data)
    if self.player:getHp() > 2 and not self.player:isNude() then return "yes" end
    if self.player:isRemoved() then
        return "yes"
    end
    local skill_number = math.random(2)
    if skill_number == 1 then
        return "yes"
    else
        return "no"
    end
end
sgs.ai_skill_choice.luayanxi_lose = function(self, choices, data)
    local comMark, hasCom = 0, 0
    for _, p in sgs.qlist(self.room:getAlivePlayers()) do
        if p:getMark("luaxtfcz_gotCompanion") > 0 then
            comMark = comMark + 1
        end
        if self.player:isFriendWith(p) and p:getMark("@companion") > 0 then
            hasCom = hasCom + 1
        end
    end
    if comMark - hasCom > 1 then
        return "yes"
    end
    return "no"
end

sgs.ai_skill_invoke.fangquan_lordliushan = sgs.ai_skill_invoke.fangquan

sgs.ai_skill_playerchosen.luapingming = function(self, targets)
    self.room:sortByActionOrder(targets)
    targets = sgs.QList2Table(targets)
    for _, p in pairs(targets) do
        if self.player:isFriendWith(p) and self:getOverflow(p) < 4 then
            return p
        end
    end
    for _, p in pairs(targets) do
        if self.player:isFriendWith(p) then
            return p
        end
    end
    return ""
end
sgs.ai_skill_invoke.luayixing = function(self, data)
    local hasArmor = false
    local hcards = self.player:getCards("h")
    for _, c in sgs.qlist(hcards) do
        if c:isKindOf("Armor") then
            self.luayixingArmor = c:getEffectiveId()
            hasArmor = true
            break
        end
    end
    if not hasArmor then
        if self.player:getArmor() and not (self.player:getArmor():objectName() == "PeaceSpell" and self.player:getHp() == 1) then
            self.luayixingArmor = self.player:getArmor():getEffectiveId()
            hasArmor = true
        end
    end
    if hasArmor then
        local targets = sgs.QList2Table(self.room:getAlivePlayers())
        self:sort(targets, "hp")
        for _, p in pairs(targets) do
            if self.player:isFriendWith(p) and p:getMark("@companion") < 1 and p:getArmor() == nil then
                self.luayixingChoice = "luayixing_toEquip"
                self.luayixingPlayer = p
                return true
            end
        end
    end

    for _, p in sgs.qlist(self.room:getAlivePlayers()) do
        if p:getArmor() and p:getArmor():objectName() == "jinxiuzhengpao" then
            if self.player:isFriendWith(p) then
                if p:hasSkills(sgs.lose_equip_skill) or p:hasShownSkills("bazhen|taidan") then
                    self.luayixingChoice = "luayixing_move"
                    return true
                elseif self.player:getHp() <= 2 or p:getHp() > 2 then
                    self.luayixingChoice = "luayixing_move"
                    return true
                end
            else
                if not p:hasSkills(sgs.lose_equip_skill) then
                    self.luayixingChoice = "luayixing_move"
                    return true
                end
            end
        end
    end
    return false
end

sgs.ai_skill_choice.luayixing = function(self, choices, data)
    return self.luayixingChoice
end
sgs.ai_skill_use["@@luayixingToEquip"] = function(self, prompt)
    return "#luayixingCard:" .. self.luayixingArmor .. ":&luayixing->" .. self.luayixingPlayer:objectName()
end

--曹叡
sgs.ai_skill_invoke.luahuituo = function(self, data)
    return true
end
sgs.ai_skill_playerchosen.luahuituo = function(self, targets)
    self.room:sortByActionOrder(targets)
    targets = sgs.QList2Table(targets)
    self:sort(targets, "hp")
    for _, p in pairs(targets) do
        if self.player:isFriendWith(p) and p:getLostHp() > 0 and not p:isRemoved() then
            return p
        end
    end
    local guojia = sgs.findPlayerByShownSkillName("tiandu")
    if guojia and self.player:isFriendWith(guojia) and guojia:getLostHp() > 0 then
        return guojia
    end
    for _, p in pairs(targets) do
        if self.player:isFriendWith(p) and not p:isRemoved() then
            return p
        end
    end
    return ""
end

local luaxinggong_skill = {}
luaxinggong_skill.name = "luaxinggong"
table.insert(sgs.ai_skills, luaxinggong_skill)
luaxinggong_skill.getTurnUseCard = function(self, inclusive)
    if self.player:hasUsed("#luaxinggongCard") then return end
    if self.player:getHp() == 1 and self:getCardsNum("Peach") < 1 and not self.player:isChained() then 
        if (self.player:hasArmorEffect("IronArmor") and not self.player:canBeChainedBy()) or self.player:hasArmorEffect("PeaceSpell") then 
            return sgs.Card_Parse("#luaxinggongCard:.:&luaxinggong")
        end
        for _, p in sgs.qlist(self.room:getAlivePlayers()) do
            if self.player:isFriendWith(p) and p:isChained() and p:objectName() ~= self.player:objectName() then
                return sgs.Card_Parse("#luaxinggongCard:.:&luaxinggong")
            end
        end
        return
    end
    if #self.friends_noself <= 0 then
        return
    else
        return sgs.Card_Parse("#luaxinggongCard:.:&luaxinggong")
    end
end

sgs.ai_skill_use_func["#luaxinggongCard"] = function(card, use, self)
    local room = self.player:getRoom()
    local targets = sgs.QList2Table(room:getAlivePlayers())
    self:sort(targets, "hp")
    for _, p in pairs(targets) do
        if self.player:isFriendWith(p) and not p:isChained() and p:objectName() ~= self.player:objectName() and
        p:hasShownSkills(sgs.masochism_skill) then
            self.luaxinggongPlayer = p
        end
    end
    if not self.luaxinggongPlayer then
        for i = #targets, 1, -1 do
            if self.player:isFriendWith(targets[i]) and targets[i]:getHp() > 1 and targets[i]:objectName() ~= self.player:objectName() and
            not targets[i]:isChained() then
                self.luaxinggongPlayer = targets[i]
            end
        end
    end
    if not self.luaxinggongPlayer then
        for _, p in pairs(targets) do
            if self:isFriend(self.player, p) and not p:isChained() and (not p:canBeChainedBy() or p:hasArmorEffect("PeaceSpell")) and
            p:objectName() ~= self.player:objectName() then
                self.luaxinggongPlayer = p
            end
        end
    end
    if not self.luaxinggongPlayer then
        for _, p in pairs(targets) do
            if self:isEnemy(p) and not p:isChained() and p:canBeChainedBy() and not p:hasArmorEffect("PeaceSpell") and
            p:getHp() == 1 and not p:hasShownSkill("jijiu") then
                self.luaxinggongPlayer = p
            end
        end
    end
    if self.luaxinggongPlayer then
        use.card = card
        if use.to then
            use.to:append(self.luaxinggongPlayer)
            self.luaxinggongPlayer = nil
        end
    end
end

sgs.ai_use_priority.luaxinggongCard = 8.3

sgs.ai_skill_choice.luaxinggong = function(self, choices, data)
    local target = data:toPlayer()
    if self:isFriend(target) or self.player:willBeFriendWith(target) then return "yes" end
    return "no"
end

--刘谌
local luazhanjue_skill = {}
luazhanjue_skill.name = "luazhanjue"
table.insert(sgs.ai_skills, luazhanjue_skill)
luazhanjue_skill.getTurnUseCard = function(self, inclusive)
    if self.player:getMark("luazhanjueDraw") > 1 or self.player:isKongcheng() then return false end
    return sgs.Card_Parse("#luazhanjueCard:.:&luazhanjue")
end

sgs.ai_skill_use_func["#luazhanjueCard"] = function(card, use, self)
    sgs.ai_use_priority.luazhanjueCard = 2.4
    local hcards = self.player:getCards("h")
    local duel = sgs.Sanguosha:cloneCard("duel")
    duel:deleteLater()

    local enemies = self:exclude(self.enemies, duel)
	local friends = self:exclude(self.friends_noself, duel)
	duel:setFlags("AI_Using")
	local n1 = self:getCardsNum("Slash")
	
	duel:setFlags("-AI_Using")
	if self.player:hasSkills("wushuang|wushuang_lvlingqi") then n1 = n1 * 2 end
	local huatuo = sgs.findPlayerByShownSkillName("jijiu")
	local targets = {}

	local canUseDuelTo = function(target)
		return self:trickIsEffective(duel, target) and self:damageIsEffective(target , sgs.DamageStruct_Normal)
	end

	for _, friend in ipairs(friends) do
		if not canUseDuelTo(friend) then continue end
		if friend:hasSkill("jieming") and self.player:hasSkill("rende") and (huatuo and self:isFriend(huatuo)) then
			table.insert(targets, friend)
		end
		if self.player:hasSkill("zhiman") and (self.player:canGetCard(friend, "j") or ((friend:hasShownSkills(sgs.lose_equip_skill) or self:needToThrowArmor(friend)) and self.player:canGetCard(friend, "e"))) then
			table.insert(targets, friend)
		end
	end

	for _, enemy in ipairs(enemies) do
		if self.player:hasFlag("duelTo_" .. enemy:objectName()) and canUseDuelTo(enemy) then
			table.insert(targets, enemy)
		end
	end

	--[[local cmp = function(a, b)
		local v1 = a:getHp()
		local v2 = getCardsNum("Slash", b, self.player) + b:getHp()

		if self:needDamagedEffects(a, self.player) then v1 = v1 + 20 end
		if self:needDamagedEffects(b, self.player) then v2 = v2 + 20 end

		if not self:isWeak(a) and a:hasShownSkill("jianxiong") then v1 = v1 + 10 end
		if not self:isWeak(b) and b:hasShownSkill("jianxiong") then v2 = v2 + 10 end

		if self:needToLoseHp(a) then v1 = v1 + 5 end
		if self:needToLoseHp(b) then v2 = v2 + 5 end

		if a:hasShownSkills(sgs.masochism_skill) then v1 = v1 + 5 end
		if b:hasShownSkills(sgs.masochism_skill) then v2 = v2 + 5 end

		if not self:isWeak(a) and a:hasShownSkill("jiang") then v1 = v1 + 5 end
		if not self:isWeak(b) and b:hasShownSkill("jiang") then v2 = v2 + 5 end

		if v1 == v2 then return sgs.getDefenseSlash(a, self) < sgs.getDefenseSlash(b, self) end

		return v1 < v2
	end

	table.sort(enemies, cmp)]]
    self:sort(enemies, "hp")

	local noresponse = false
	local noresponselist = duel:getTag("NoResponse"):toStringList()--新增卡牌无法响应
	if noresponselist and table.contains(noresponselist,"_ALL_PLAYERS") then
		noresponse = true
	end

	for _, enemy in ipairs(enemies) do
		local useduel
		local n2 = getCardsNum("Slash", enemy, self.player)--ai经常对明天兵决斗？
		if enemy:hasSkills("wushuang|wushuang_lvlingqi") then n2 = n2 * 2 end
		if sgs.card_lack[enemy:objectName()]["Slash"] == 1 then n2 = 0 end
		if noresponselist and table.contains(noresponselist,enemy:objectName()) then
			noresponse = true
		end
		useduel = n1 >= n2 or self:needToLoseHp(self.player, nil, nil, true) or noresponse
					or self:needDamagedEffects(self.player, enemy) or (n2 < 1 and sgs.isGoodHp(self.player, self.player))
					or ((self.player:hasSkill("jianxiong") or self.player:hasFlag("shuangxiong")) and sgs.isGoodHp(self.player, self.player)
						and n1 + self.player:getHp() >= n2 and self:isWeak(enemy))

		if self:objectiveLevel(enemy) > 3 and canUseDuelTo(enemy) and not self:cantbeHurt(enemy) and useduel and sgs.isGoodTarget(enemy, enemies, self) then
			if not table.contains(targets, enemy) then table.insert(targets, enemy) end
		end
	end

	if #targets > 0 then
		local targets_num = 1 -- + sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_ExtraTarget, self.player, duel)
		--if use.isDummy and use.xiechan then targets_num = 100 end
		local enemySlash = 0
		local setFlag = false

		use.card = card

		for i = 1, #targets, 1 do
			local n2 = getCardsNum("Slash", targets[i], self.player)
			if sgs.card_lack[targets[i]:objectName()]["Slash"] == 1 then n2 = 0 end
			if self:isEnemy(targets[i]) then enemySlash = enemySlash + n2 end

			if use.to then
				if i == 1 then
					use.to:append(targets[i])
				end
				if not setFlag and self.player:getPhase() == sgs.Player_Play and self:isEnemy(targets[i]) then
					self.player:setFlags("duelTo" .. targets[i]:objectName())
					setFlag = true
				end
				if use.to:length() == targets_num then return end
			end
		end
	end
end

local luazhanjue_lordliushan_skill = {}
luazhanjue_lordliushan_skill.name = "luazhanjue_lordliushan"
table.insert(sgs.ai_skills, luazhanjue_lordliushan_skill)
luazhanjue_lordliushan_skill.getTurnUseCard = luazhanjue_skill.getTurnUseCard
sgs.ai_skill_use_func["#luazhanjueCard_lordliushan"] = sgs.ai_skill_use_func["#luazhanjueCard"]

--孙綝
sgs.ai_skill_invoke.luazhuanxing = function(self, data)
    local hecards = self.player:getCards("he")
    local slashCards = self:getCards("Slash")
    local slashNum = self:getCardsNum("Slash")
    local room = self.player:getRoom()
    local current = room:getCurrent()
    local jcards = self.player:getCards("j")
    local isSelf, hasShortage = false, false
    local slashCount = 0
    if current:objectName() == self.player:objectName() then isSelf = true end
    for _, c in sgs.qlist(jcards) do
        if c:isKindOf("SupplyShortage") then hasShortage = true end
    end
    
    if slashNum > 0 and not isSelf then
        if current:hasShownSkill("zhente") then
            for _, slash in pairs(slashCards) do
                if slash:isBlack() or not self:slashIsEffective(slash, current) then 
                    self.luazhuanxingSlash = slash:toString()
                    self.luazhuanxingChoice = "luazhuanxingSlash"
                    return true
                end
            end
        elseif current:hasShownSkill("tianxiang") then
            if current:getHandcardNum() > 1 then
                for _, slash in pairs(slashCards) do
                    if current:hasShownSkill("jiang") then
                        slashCount = slashCount + 1
                        if slash:isRed() and self:slashIsEffective(slash, current) then
                            slashCount = 0
                            self.luazhuanxingSlash = slash:toString()
                            self.luazhuanxingChoice = "luazhuanxingSlash"
                            return true
                        end
                        if slashCount == slashNum and self:slashIsEffective(slash, current) then
                            slashCount = 0
                            self.luazhuanxingSlash = slash:toString()
                            self.luazhuanxingChoice = "luazhuanxingSlash"
                            return true
                        end
                    else
                        if self:slashIsEffective(slash, current) then
                            self.luazhuanxingSlash = slash:toString()
                            self.luazhuanxingChoice = "luazhuanxingSlash"
                            return true
                        end
                    end
                end
            end
        elseif current:hasShownSkill("liuli") then
            local targets = sgs.SPlayerList()
            for _, p in sgs.qlist(room:getAlivePlayers()) do
                if not self.player:isFriendWith(p) then
                    targets:append(p)
                end
            end
            targets = sgs.QList2Table(targets)
            if self:canLiuli(current, targets) then
                for _, slash in pairs(slashCards) do
                    self.luazhuanxingSlash = slash:toString()
                    self.luazhuanxingChoice = "luazhuanxingSlash"
                    return true
                end
            end
        elseif current:hasShownSkills("jiebuqu|buqu") and current:getPile("scars"):length() < 4 then
            for _, slash in pairs(slashCards) do
                if current:hasShownSkill("jiang") then
                    if slash:isRed() and not self:slashIsEffective(slash, current) then
                        slashCount = 0
                        self.luazhuanxingSlash = slash:toString()
                        self.luazhuanxingChoice = "luazhuanxingSlash"
                        return true
                    end
                else
                    slashCount = slashCount + 1
                    if not self:slashIsEffective(slash, current) then
                        self.luazhuanxingSlash = slash:toString()
                        self.luazhuanxingChoice = "luazhuanxingSlash"
                        return true
                    end
                    if slashCount == slashNum then
                        slashCount = 0
                        self.luazhuanxingSlash = slash:toString()
                        self.luazhuanxingChoice = "luazhuanxingSlash"
                        return true
                    end
                end
            end
        else
            for _, slash in pairs(slashCards) do
                if not self:slashIsEffective(slash, current) then
                    self.luazhuanxingSlash = slash:toString()
                    self.luazhuanxingChoice = "luazhuanxingSlash"
                    return true
                end
            end
            if current:getHp() > 2 then
                local targets = {}
                for _, p in sgs.qlist(self.enemies) do
                    if sgs.isGoodTarget(p, self.enemies, self) then
                        if current:hasShownSkill("jiang") then
                            for _, slash in pairs(slashCards) do
                                if slash:isRed() then
                                    self.luazhuanxingSlash = slash:toString()
                                    self.luazhuanxingChoice = "luazhuanxingSlash"
                                    return true
                                end
                            end
                        else
                            for _, slash in pairs(slashCards) do
                                self.luazhuanxingSlash = slash:toString()
                                self.luazhuanxingChoice = "luazhuanxingSlash"
                                return true
                            end
                        end
                    end
                end
            end
        end
    end

    if not hasShortage then
        local sunquan = self.room:getLord("wu")
        if not sunquan then return false end
        local n = sunquan:getPile("flame_map"):length()
        if n > 0 then
            return false
        end
        hecards = sgs.QList2Table(hecards)
        self:sortByUseValue(hecards)
        for _, c in pairs(hecards) do
            if c:isBlack() and (c:isKindOf("BasicCard") or c:isKindOf("EquipCard")) and not c:isKindOf("JadeSeal") then
                self.luazhuanxingShortage = c:getId()
                break
            end
        end
        if self.luazhuanxingShortage then
            if isSelf then
                self.luazhuanxingChoice = "luazhuanxingShortage"
                return true
            end
            if current:hasShownSkill("zhuwei") and current:getHandcardNum() > 1 then
                self.luazhuanxingChoice = "luazhuanxingShortage"
                return true
            elseif self:getOverflow(current) > 1 then
                self.luazhuanxingChoice = "luazhuanxingShortage"
                return true
            end
        end
    end
    return false
end
sgs.ai_skill_choice.luazhuanxing = function(self, choices, data)
    if self.luazhuanxingChoice then return self.luazhuanxingChoice end
end
sgs.ai_skill_cardask["@luazhuanxing_slash"] = function(self)
    if self.luazhuanxingSlash then return self.luazhuanxingSlash end
end
sgs.ai_skill_playerchosen.luazhuanxing =  sgs.ai_skill_playerchosen.damage

sgs.ai_skill_use["@@luazhuanxingShortage"] = function(self, prompt, method)
    if self.luazhuanxingShortage then
        local cardid = self.luazhuanxingShortage
        self.luazhuanxingShortage = nil
        return "#luazhuanxingCard:" .. cardid .. ":&luazhuanxing"
    end
    return ""
end

--君曹丕
sgs.ai_skill_invoke.luahuandou = function(self, data)
    return true
end
sgs.ai_skill_playerchosen["luahuandou_move"] = function(self, targets)
    targets = sgs.QList2Table(targets)
    local hasThreaten = false
    local hcard = self.player:getCards("h")
    for _, c in sgs.qlist(hcard) do
        if c:isKindOf("ThreatenEmperor") then
            hasThreaten = true
            break
        end
    end
    if self.player:hasSkills("daoshu") or (hasThreaten and not self.player:isBigKingdomPlayer()) then
        for _, p in pairs(targets) do
            if p:getTreasure() and p:getTreasure():isKindOf("JadeSeal") then
                return p
            end
        end
    end
    for _, p in pairs(targets) do
        if not self.player:isFriendWith(p) and not p:hasShownSkills(sgs.lose_equip_skill) and p:getTreasure() then
            if p:hasTreasure("siming") then
                self.luahuandouTre = "siming"
            end
            return p
        end
    end
    return ""
end
sgs.ai_skill_playerchosen["luahuandou_get"] = function(self, targets)
    self.room:sortByActionOrder(targets)
    if self.luahuandouTre == "siming" then
        self.luahuandouTre = nil
        local totargets = sgs.QList2Table(targets)
        self:sort(totargets, "hp")
        for _, p in ipairs(sgs.reverse(totargets)) do
            if not self:isFriend(p) then
                return p
            end
        end
    end
    for _, p in sgs.qlist(targets) do
        if self.player:isFriendWith(p) then
            return p
        end
    end
    for _, p in sgs.qlist(targets) do
        if self:isFriend(p) then
            return p
        end
    end
    return ""
end

sgs.ai_skill_playerchosen.fangzhu_lordcaopi = sgs.ai_skill_playerchosen.fangzhu

local luachenyin_skill = {}
luachenyin_skill.name = "luachenyin"
table.insert(sgs.ai_skills, luachenyin_skill)
luachenyin_skill.getTurnUseCard = function(self, inclusive)
    if self.player:hasUsed("#luachenyinCard") then return false end
    local suit_spade = "luachenyin_spade"
    local suit_club = "luachenyin_club"
    local suit_diamond = "luachenyin_diamond"
    local suit_heart = "luachenyin_heart"
    if self.player:getPlayerNumWithSameKingdom("AI", "wei", 1) > 1 and self.player:hasFlag(suit_spade) and 
    self.player:hasFlag(suit_club) and self.player:hasFlag(suit_diamond) and self.player:hasFlag(suit_heart) then
        local hpIs1, hpOver1, hcOver = {}, {}, {}
        for _, p in pairs(self.friends_noself) do
            if p:getSeemingKingdom() == "wei" and p:canRecover() and not p:isNude() then
                if p:getHp() == 1 then
                    table.insert(hpIs1, p)
                elseif p:isWounded() then
                    table.insert(hpOver1, p)
                elseif self:getOverflow(p) > 2 then
                    table.insert(hcOver, p)
                end
            end
        end
        if #hpIs1 > 0 then
            sgs.ai_use_priority.luachenyinCard = 8.2
            self.luachenyinTarget = hpIs1[1]
            return sgs.Card_Parse("#luachenyinCard:.:&luachenyin")
        elseif #hpOver1 > 0 then
            sgs.ai_use_priority.luachenyinCard = 8.2
            self.luachenyinTarget = hpOver1[1]
            return sgs.Card_Parse("#luachenyinCard:.:&luachenyin")
        elseif #hcOver > 0 then
            sgs.ai_use_priority.luachenyinCard = 4.3
            self.luachenyinTarget = hcOver[1]
            return sgs.Card_Parse("#luachenyinCard:.:&luachenyin")
        end
    end
    if self.player:isNude() then return false end
    if (self:getOverflow() - 2 >= 0) or not (self:getCardsNum("Peach") > 0 and self.player:getHandcardNum() <= 2) then
        local hasThreaten = false
        local hcard = self.player:getCards("h")
        for _, c in sgs.qlist(hcard) do
            if c:isKindOf("ThreatenEmperor") then
                hasThreaten = true
                break
            end
        end
        if not (hasThreaten and self.player:isBigKingdomPlayer()) then
            sgs.ai_use_priority.luachenyinCard = 2.1
            self.luachenyinTarget = self.player
            return sgs.Card_Parse("#luachenyinCard:.:&luachenyin")
        end
    end
    return false
end
sgs.ai_skill_use_func["#luachenyinCard"] = function(card, use, self)
    if self.luachenyinTarget then
        use.card = card
        local target = self.luachenyinTarget
        if use.to then
            use.to:append(target)
        end
    end
end
sgs.ai_use_priority.luachenyinCard = 2.1

--刘焉
sgs.ai_skill_invoke.luazifeng = function(self, data)
    local current = self.room:getCurrent()
    if self.player:getActualGeneral1Name() ~= "lualiuyan" and self.player:getActualGeneral2Name() ~= "lualiuyan" then
        return false
    end
    if current:getNextAlive():objectName() == self.player:objectName() and self.player:faceUp() and
    self:willSkipPlayPhase() then 
        return false
    end
    if self.player:isRemoved() and not self:willSkipPlayPhase() then
        return false
    end
    return true
end

sgs.ai_skill_use["@@luazifengToIndu"] = function(self, prompt)
    local card_ids = self.player:getPile("luazifengIndu")
    return "#luazifengCard:" .. card_ids:first() .. ":&luazifeng"
end

sgs.ai_skill_choice.luajuxian = function(self, choices)
    local notDiscard = 0
    local hecards = self.player:getCards("he")
    hecards = sgs.QList2Table(hecards)
    for _, c in pairs(hecards) do
        if c:isKindOf("Armor") or c:isKindOf("DefensiveHorse") or c:isKindOf("SixDragons") then
            notDiscard = notDiscard + 1
        end
    end
    if notDiscard > 2 or #hecards ~= notDiscard then
        for _, enemy in pairs(self.enemies) do
            if sgs.isGoodTarget(enemy, self.enemies, self) then
                return "luajuxianDamage"
            end
        end
    end
    return "luajuxianDraw"
end
sgs.ai_skill_playerchosen.luajuxian = sgs.ai_skill_playerchosen.damage

--钟繇
sgs.ai_skill_invoke.luazuoding = function(self, data)
    local yuanshu = sgs.findPlayerByShownSkillName("weidi")
	if yuanshu and self:isEnemy(yuanshu) and yuanshu:getPhase() <= sgs.Player_Play and not 
    yuanshu:hasUsed("WeidiCard") then return false end
    local use = data:toCardUse()
    assert(use)
    local targets = {}
    for _, p in sgs.qlist(use.to) do
        if p:isAlive() and self.player:isFriendWith(p) then
            table.insert(targets, p)
        end
    end
    if #targets > 0 then
        self:sort(targets, "handcard")
        self.luazuodingTarget = targets[1]
        return true
    else
        for _, p in sgs.qlist(use.to) do
            if p:isAlive() and self:isFriend(p) then
                table.insert(targets, p)
            end
        end
        if #targets > 0 then
            self:sort(targets, "handcard")
            self.luazuodingTarget = targets[1]
            return true
        end
    end
    return false
end
sgs.ai_skill_playerchosen.luazuoding = function(self, targets)
    if self.luazuodingTarget then return self.luazuodingTarget end
    return ""
end

local luahuomo_skill = {}
luahuomo_skill.name = "luahuomo"
table.insert(sgs.ai_skills, luahuomo_skill)
luahuomo_skill.getTurnUseCard = function(self, inclusive)
    if self.player:hasFlag("luahuomo_lose") then return false end
    local hecards = self.player:getCards("he")
    local notBasic = {}
    for _, c in sgs.qlist(hecards) do
        if c:isBlack() and c:getTypeId() ~= sgs.Card_TypeBasic then
            table.insert(notBasic, c)
        end
    end
    if #notBasic <= 0 then return false end
    self:sortByUseValue(notBasic, true)
    local c = notBasic[1]
    if self.player:getLostHp() > 0 then
        local skillcard = sgs.Card_Parse("peach:luahuomo[no_suit:0]=" .. c:getEffectiveId() .. "&luahuomo")
        assert(skillcard)
        return skillcard
    end
    if self:getCardsNum("Slash") > 0 then
        for _, enemy in pairs(self.enemies) do
            if sgs.isGoodTarget(enemy, self.enemies, self) and self.player:inMyAttackRange(enemy) then
                local skillcard = sgs.Card_Parse("analeptic:luahuomo[no_suit:0]=" .. c:getEffectiveId() .. "&luahuomo")
                assert(skillcard)
                return skillcard
            end
        end
    else
        if #notBasic > 2 and self:slashIsAvailable(self.player) then
            self:sort(self.enemies, "hp")
            for _, enemy in pairs(self.enemies) do
                if self.player:canSlash(enemy, true) and sgs.isGoodTarget(enemy, self.enemies, self) and self:inMyAttackRange(enemy) then
                    if enemy:hasArmorEffect("Vine") then
                        local skillcard = sgs.Card_Parse("fire_slash:luahuomo[no_suit:0]=" .. c:getEffectiveId() .. "&luahuomo")
                        assert(skillcard)
                        return skillcard
                    else
                        local skillcard = sgs.Card_Parse("slash:luahuomo[no_suit:0]=" .. c:getEffectiveId() .. "&luahuomo")
                        assert(skillcard)
                        return skillcard
                    end
                end
            end
        end
    end
    return false
end
sgs.ai_cardsview.luahuomo = function(self, class_name, player)
    if self.player:hasFlag("luahuomo_lose") then return end
    local hecards = self.player:getCards("he")
    local notBasic = {}
    for _, c in sgs.qlist(hecards) do
        if c:isBlack() and c:getTypeId() ~= sgs.Card_TypeBasic then
            table.insert(notBasic, c:getId())
        end
    end
    if #notBasic <= 0 then return end
	if class_name == "Analeptic" then
        return ("analeptic:luahuomo[no_suit:0]=" .. notBasic[1] .. "&luahuomo")
	end
    if class_name == "Peach" then
        return ("peach:luahuomo[no_suit:0]=" .. notBasic[1] .. "&luahuomo")
    end
    if class_name == "Jink" then
        return ("jink:luahuomo[no_suit:0]=" .. notBasic[1] .. "&luahuomo")
    end
    if class_name == "Slash" then
        return ("slash:luahuomo[no_suit:0]=" .. notBasic[1] .. "&luahuomo")
    end
    return
end

sgs.ai_cardneed.luahuomo = function(to, card)
	return card:isBlack() and card:getTypeId() ~= sgs.Card_TypeBasic
end
--钟繇：出牌阶段优先发动【活墨】，处理完活墨之后再按照原来的出牌顺序用其余的牌
--（活墨一旦在本阶段失去过牌就会失效，必须排在其它用牌之前）
local luahuomo_getTurnUse = SmartAI.getTurnUse
function SmartAI:getTurnUse()
    local cards = luahuomo_getTurnUse(self)
    if self.player:hasSkill("luahuomo") and not self.player:hasFlag("luahuomo_lose") then
        local has_huomo = false
        for _, card in ipairs(cards) do--活墨卡已经被正常收集
            if card:getSkillName() == "luahuomo" then
                has_huomo = true
                break
            end
        end
        if not has_huomo then--getTurnUse 遇到优先级>=10的牌会提前结束遍历，这里补一张进队首
            local skillcard = luahuomo_skill.getTurnUseCard(self, false)
            if skillcard then table.insert(cards, 1, skillcard) end
        end
    end
    return cards
end

local luahuomo_sortByDynamicUsePriority = SmartAI.sortByDynamicUsePriority
function SmartAI:sortByDynamicUsePriority(cards)
    luahuomo_sortByDynamicUsePriority(self, cards)--先按原来的优先级排序
    if not self.player or not self.player:hasSkill("luahuomo") or self.player:hasFlag("luahuomo_lose") then return end
    local huomo, others = {}, {}
    for _, card in ipairs(cards) do
        if card:getSkillName() == "luahuomo" then
            table.insert(huomo, card)
        else
            table.insert(others, card)
        end
    end
    if #huomo == 0 then return end
    local index = 0--活墨转化的牌整体提到最前，其内部与其它牌的顺序保持不变
    for _, card in ipairs(huomo) do
        index = index + 1
        cards[index] = card
    end
    for _, card in ipairs(others) do
        index = index + 1
        cards[index] = card
    end
end

--州郡领兵印
sgs.ai_skill_choice["provinceSeal_give"] = function(self, choices, data)
    local target = data:toPlayer()
    local hcards = self.player:getCards("h")
    local ecards = self.player:getCards("e")
    local hecards = self.player:getCards("he")
    hecards = sgs.QList2Table(hecards)
    ecards = sgs.QList2Table(ecards)
    hcards = sgs.QList2Table(hcards)
    local jiangwaifeiyi = sgs.findPlayerByShownSkillName("shoucheng")
    if self.player:hasSkills("kanpo|jijiu|beige") and #hcards < 3 and not (jiangwaifeiyi and self.player:isFriendWith(jiangwaifeiyi)) then return "no" end
    if target:getPhase() <= sgs.Player_Play and not self:willSkipPlayPhase(target) and self.player:isFriendWith(target) then
        if target:hasShownSkills("paoxiao|kuangcai") or (target:getWeapon() and target:getWeapon():objectName() == "Crossbow") then
            if self:getCardsNum("Slash") > 0 then
                for _, c in pairs(hcards) do
                    if c:isKindOf("Slash") then
                        self.provinceSealCard = c:getId()
                        return "yes"
                    end
                end
            end
        elseif target:hasShownSkill("luayixing") then
            local armorCard = 0
            if self.player:getArmor() then
                armorCard = self.player:getArmor():getId()
            else
                for _, c in pairs(hcards) do
                    if c:isKindOf("Armor") then
                        armorCard = c:getId()
                    end
                end
            end
            if armorCard > 0 then
                self.provinceSealCard = armorCard
                return "yes"
            end
        elseif self.player:hasShownSkills(sgs.lose_equip_skill) and self.player:getEquips() then
            if self.player:getWeapon() then
                if not target:getWeapon() or (self.player:getWeapon():objectName() == "Crossbow" and target:getHandcardNum() > 5) then
                    self.provinceSealCard = self.player:getWeapon():getId()
                    return "yes"
                end
            end
            if self.player:getTreasure() and self.player:getTreasure():objectName() == "LuminousPearl" and not 
            self.player:hasShownSkill("jubao") then
                self.provinceSealCard = self.player:getTreasure():getId()
                return "yes"
            end
            if not self.player:getEquips():isEmpty() then
                local len = self.player:getEquips():length()
                local n = math.random(len)
                local equip = self.player:getEquips():at(n - 1)
                self.provinceSealCard = equip:getId()
                return "yes"
            end
        elseif target:hasShownSkills("wangxi|xingshang") then
            if self.player:getWeapon() and self.player:getWeapon():objectName() == "Crossbow" then
                self.provinceSealCard = self.player:getWeapon():getId()
                return "yes"
            end
            for _, c in pairs(hcards) do
                if c:isKindOf("Crossbow") then
                    self.provinceSealCard = c:getId()
                    return "yes"
                end
            end
        elseif target:hasShownSkill("jili") then
            if self.player:getWeapon() then
                self.provinceSealCard = self.player:getWeapon():getId()
                return "yes"
            end
            for _, c in pairs(hcards) do
                if c:isKindOf("Weapon") then
                    self.provinceSealCard = c:getId()
                    return "yes"
                end
            end
        elseif target:hasShownSkill("guose") then
            for _, c in pairs(hecards) do
                if c:getSuitString() == "diamond" then
                    self.provinceSealCard = c:getId()
                    return "yes"
                end
            end
        elseif target:hasShownSkill("jieshuangxiong") and target:hasFlag("jieshuangxiongUsed") then
            if target:hasFlag("jieshuangxiong_Black") then
                for _, c in pairs(hecards) do
                    if c:isRed() then
                        self.provinceSealCard = c:getId()
                        return "yes"
                    end
                end
            elseif target:hasFlag("jieshuangxiong_Red") then
                for _, c in pairs(hecards) do
                    if c:isBlack() then
                        self.provinceSealCard = c:getId()
                        return "yes"
                    end
                end
            elseif target:hasShownSkill("shushen") and target:getLostHp() > 0 and self:getCardsNum("Peach") > 0 then
                for _, c in pairs(hcards) do
                    if c:isKindOf("Peach") then
                        self.provinceSealCard = c:getId()
                        return "yes"
                    end
                end
            elseif target:hasShownSkill("huoji") then
                for _, c in pairs(hecards) do
                    if c:isRed() then
                        self.provinceSealCard = c:getId()
                        return "yes"
                    end
                end
            elseif target:hasShownSkill("guishu") then
                for _, c in pairs(hecards) do
                    if c:getSuitString() == "spade" then
                        self.provinceSealCard = c:getId()
                        return "yes"
                    end
                end
            end
        end
        if target:getLostHp() > 1 and self:getCardsNum("Peach") > 0 then
            for _, c in pairs(hcards) do
                if c:isKindOf("Peach") then
                    self.provinceSealCard = c:getId()
                    return "yes"
                end
            end
        end
        for _, c in pairs(hecards) do
            if c:getTypeId() == sgs.Card_TypeTrick and not c:isKindOf("Nullification") then
                self.provinceSealCard = c:getId()
                return "yes"
            end
        end
        if ((jiangwaifeiyi and jiangwaifeiyi:isAlive() and self.player:isFriendWith(jiangwaifeiyi)) or self:needKongcheng()) and 
        self.player:getHandcardNum() == 1 then
            for _, c in pairs(hcards) do
                self.provinceSealCard = c:getId()
                return "yes"
            end
        end
    elseif target:getPhase() > sgs.Player_Discard and self.player:isFriendWith(target) then
        if target:hasShownSkill("jijiu") then
            for _, c in pairs(hecards) do
                if c:isRed() then
                    self.provinceSealCard = c:getId()
                    return "yes"
                end
            end
        elseif target:hasShownSkill("kanpo") then
            for _, c in pairs(hecards) do
                if c:isBlack() then
                    self.provinceSealCard = c:getId()
                    return "yes"
                end
            end
        end
    end
    if self:isFriend(target) and self:getCardsNum("Jink") > 2 then
        for _, c in pairs(hcards) do
            if c:isKindOf("Jink") then
                self.provinceSealCard = c:getId()
                return "yes"
            end
        end
    end
    return "no"
end
sgs.ai_skill_exchange["provinceSeal_give"] = function(self, pattern, max_num, min_num, expand_pile)
    if self.provinceSealCard > 0 then
        return self.provinceSealCard
    end
    return {}
end
sgs.ai_skill_invoke["provinceSeal"] = true
sgs.ai_skill_choice["proSeal_choose1"] = function(self, choices)
    local hasPeace, hasCross = false, false
    local hecards = self.player:getCards("he")
    for _, c in sgs.qlist(hecards) do
        if c:isKindOf("PeaceSpell") then
            hasPeace = true
        elseif c:isKindOf("Crossbow") then
            hasCross = true
        end
    end
    Global_room:writeToConsole("pass1")
    if self.player:hasSkills("qiaobian|qiaobian_egf|lirang") or self:needKongcheng() or hasPeace then
        self.proSearlChoose1 = "provinceSeal_add2"
        self.proSearlChoose2 = "provinceSeal_reduceMod"
        return "provinceSeal_draw"
    elseif self:willSkipDrawPhase() then
        self.proSearlChoose1 = "provinceSeal_add2"
        self.proSearlChoose2 = "provinceSeal_reduceDraw"
        return "provinceSeal_mod"
    elseif self:willSkipPlayPhase() and not self.player:hasSkill("keji") then
        self.proSearlChoose1 = "provinceSeal_add1"
        self.proSearlChoose2 = "provinceSeal_reduceSlash"
        return "provinceSeal_mod"
    elseif self.player:hasSkills("paoxiao|kuangcai") or hasCross or (self:willSkipPlayPhase() and self.player:hasSkill("keji")) then
        self.proSearlChoose1 = "provinceSeal_add2"
        self.proSearlChoose2 = "provinceSeal_reduceSlashAndMod"
        return "provinceSeal_draw"
    elseif self.player:hasSkill("shenwei") and self:getCardsNum("Slash") > 0 and not self:willSkipDrawPhase() then
        self.proSearlChoose1 = "provinceSeal_add2"
        self.proSearlChoose2 = "provinceSeal_reduceMod"
        return "provinceSeal_slash"
    elseif self.player:getHandcardNum() <= 1 and self.player:getMaxCards() >= 3 then
        self.proSearlChoose1 = "provinceSeal_add1"
        self.proSearlChoose2 = "provinceSeal_reduceMod"
        return "provinceSeal_draw"
    elseif (self.player:getMark("##luajpzzg_killer") > 0 and self:getCardsNum("Slash") <= 1) or self.player:hasSkill("paoxiao|kuangcai") then
        self.proSearlChoose1 = "provinceSeal_add1"
        self.proSearlChoose2 = "provinceSeal_reduceSlash"
        return "provinceSeal_draw"
    elseif self:getCardsNum("Slash") > 1 then
        self.proSearlChoose1 = "provinceSeal_add1"
        self.proSearlChoose2 = "provinceSeal_reduceMod"
        return "provinceSeal_slash"
    end
    return "cancel"
end
sgs.ai_skill_choice["proSeal_choose2"] = function(self, choices)
    if self.proSearlChoose1 ~= nil then
        return self.proSearlChoose1
    end
end
sgs.ai_skill_choice["proSeal_choose3"] = function(self, choices)
    if self.proSearlChoose2 ~= nil then
        return self.proSearlChoose2
    end
end

--蔡邕
sgs.ai_skill_invoke.luazhudian = function(self, data)
    local yuanshu = sgs.findPlayerByShownSkillName("weidi")
	if yuanshu and self:isEnemy(yuanshu) and yuanshu:getPhase() <= sgs.Player_Play and not 
    yuanshu:hasUsed("WeidiCard") then return false end
    local use = data:toCardUse()
    if self.player:getHandcardNum() == 1 and self.player:getEquips():isEmpty() then
        local hcard = self.player:getCards("h"):first()
        if (not hcard:isKindOf("Peach") or not hcard:isKindOf("Analeptic")) and not self:isFriend(use.from) then
            if use.card:isKindOf("Slash") and self:slashIsEffective(use.card, self.player, use.from) and not
            hcard:isKindOf("Jink") then
                return false
            elseif use.card:isKindOf("SavageAssault") and self:trickIsEffective(use.card, self.player, use.from) and not
            hcard:isKindOf("Slash") then
                return false
            end
        end
    end
    local dis_card = self:askForDiscard("dummy_reason", 1, 1, false, true)
    self.luazhudianRecast = dis_card[1]
    return true
end
sgs.ai_skill_exchange.luazhudian = function(self, pattern, max_num, min_num, expand_pile)
    if self.luazhudianRecast then
        return self.luazhudianRecast
    end
    return {}
end
sgs.ai_skill_choice.luazhudian = function(self, choices)
    return "yes"
end

--[[local luabotong_skill = {}
luabotong_skill.name = "luabotong"
table.insert(sgs.ai_skills, luabotong_skill)
luabotong_skill.getTurnUseCard = function(self, inclusive)
    local hecards = self.player:getCards("he")
    hecards = sgs.QList2Table(hecards)
    if #hecards < 4 then return end
    local suitTable = {spade = false, club = false, diamond = false, heart = false}
    for i = 1, #hecards do
        if not suitTable[hecards[i]:getSuitString()] then 
            suitTable[hecards[i]:getSuitString()] = true
        end
        if i == #hecards then
            for j = 1, 4 do
                if not suitTable[j] then return end
            end
        end
    end
    --有四色
    self:sortByUseValue(hecards, true)
    local btCards = {}
    for _, c in pairs(hecards) do
        if suitTable[c:getSuitString()] then
            table.insert(btCards, c:getEffectiveId())
            suitTable[c:getSuitString()] = nil
        end
        if #suitTable == 0 then break end
    end
    if self.player:getLostHp() > 0 then
        if self:getCardsNum("Peach") == 0 then
            local skillcard = sgs.Card_Parse("peach:luabotong[no_suit:0]=" .. table.concat(btCards, "+") .. "luabotong")
            assert(skillcard)
            return skillcard
        else
            local hasFriend = false
            for _, p in pairs(self.friends_noself) do
                if p:isAlive() and self.player:isFriendWith(p) and not self:willSkipPlayPhase(p) then
                    local skillcard = sgs.Card_Parse("peach:luabotong[no_suit:0]=" .. table.concat(btCards, "+") .. "luabotong")
                    assert(skillcard)
                    return skillcard
                end
            end
        end
    end
    if self:getOverflow() > 2 then
        if sgs.Analeptic_IsAvailable(self.player) then
            local skillcard = sgs.Card_Parse("analeptic:luabotong[no_suit:0]=" .. table.concat(btCards, "+") .. "luabotong")
            assert(skillcard)
            return skillcard
        end
        if self:slashIsAvailable(self.player) then
            self:sort(self.enemies, "hp")
            for _, enemy in pairs(self.enemies) do
                if self.player:canSlash(enemy, true) and sgs.isGoodTarget(enemy, self.enemies, self) and self:inMyAttackRange(enemy) then
                    if enemy:hasArmorEffect("Vine") then
                        local skillcard = sgs.Card_Parse("fire_slash:luabotong[no_suit:0]=" .. table.concat(btCards, "+") .. "luabotong")
                        assert(skillcard)
                        return skillcard
                    else
                        local skillcard = sgs.Card_Parse("slash:luabotong[no_suit:0]=" .. table.concat(btCards, "+") .. "luabotong")
                        assert(skillcard)
                        return skillcard
                    end
                end
            end
        end
    end
end
sgs.ai_cardsview.luabotong = function(self, class_name, player)
    local hecards = self.player:getCards("he")
    hecards = sgs.QList2Table(hecards)
    if #hecards < 4 then return "" end
    local suitTable = {spade = false, club = false, diamond = false, heart = false}
    for i = 1, #hecards do
        if not suitTable[hecards[i]:getSuitString()] then 
            suitTable[hecards[i]:getSuitString()] = true
        end
        if i == #hecards then
            for j = 1, 4 do
                if not suitTable[j] then return "" end
            end
        end
    end
    --有四色
    self:sortByUseValue(hecards, true)
    local btCards = {}
    for _, c in pairs(hecards) do
        if suitTable[c:getSuitString()] then
            table.insert(btCards, c:getEffectiveId())
            suitTable[c:getSuitString()] = nil
        end
        if #suitTable == 0 then break end
    end
    if class_name == "Analeptic" then
		return ("analeptic:luabotong[no_suit:0]=" .. table.concat(btCards, "+") .. "&luabotong")
	end
    if class_name == "Peach" then
        return ("peach:luabotong[no_suit:0]=" .. table.concat(btCards, "+") .. "&luabotong")
    end
    if class_name == "Jink" then
        return ("jink:luabotong[no_suit:0]=" .. table.concat(btCards, "+") .. "&luabotong")
    end
    if class_name == "Slash" then
        return ("slash:luabotong[no_suit:0]=" .. table.concat(btCards, "+") .. "&luabotong")
    end
end
sgs.ai_use_priority.luabotong = 3.2
sgs.ai_skill_askforyiji.luabotong = sgs.ai_skill_askforyiji.lirang]]

--张松
sgs.ai_skill_invoke.luaxiantu = function(self, data)
    local room = self.player:getRoom()
    local current = room:getCurrent()
    local hasCross, hasfazheng, hasmin, hasjudge = false, false, false, false
    if current:hasShownSkill("paoxiao") or (current:getWeapon() and current:getWeapon():objectName() == "Crossbow") then 
        hasCross = true
    end
    if not hasCross and not self.player:isNude() then
        for _, c in sgs.qlist(self.player:getCards("he")) do
            if c:isKindOf("Crossbow") then
                hasCross = true
                break
            end
        end
    end
    local fazheng = sgs.findPlayerByShownSkillName("xuanhuo")
    if fazheng and self.player:isFriendWith(fazheng) then hasfazheng = true end
    for _, p in sgs.qlist(room:getOtherPlayers(self.player)) do
        if p:isAlive() and not self.player:isFriendWith(p) and p:getHp() < 3 and current:inMyAttackRange(p) and not (
        p:hasShownSkill("jiebuqu")) then
            hasmin = true
        end
    end
    if not current:getJudgingArea():isEmpty() then hasjudge = true end

    if current:hasShownSkills("jizhi|paoxiao|jili|qianxi") or ((hasfazheng or hasCross) and (current:getHandcardNum() > 5 or 
    current:getMark("@firstshow") > 0)) and hasmin and not current:hasSkill("xuanhuo") then
        self.luaxiantuChoice = "luaxiantuDraw"
    end
    if self.luaxiantuChoice and hasjudge then
        self.luaxiantuChoice = "luaxiantuGet"
    end
    if self.luaxiantuChoice then return true end
    return false
end
sgs.ai_skill_choice.luaxiantu = function(self, choices)
    if self.luaxiantuChoice then return self.luaxiantuChoice end
end
sgs.ai_skill_playerchosen.luaxiantu = function(self, targets)
    return self.room:getCurrent()
end
sgs.ai_skill_cardchosen.luaxiantu = function(self, who, flags, method, disable_list)
    local jcards = who:getCards("j")
    local hasIndu, hasShort, hasLight = false, false, false
    for _, c in sgs.qlist(jcards) do
        if c:isKindOf("Indulgence") then
            hasIndu = true
            self.luaxiantuJcardIndu = c:getId()
        elseif c:isKindOf("SupplyShortage") then
            hasShort = true
            self.luaxiantuJcardShort = c:getId()
        else
            hasLight = true
            self.luaxiantuJcardLight = c:getId()
        end
    end
    if hasIndu then
        return self.luaxiantuJcardIndu
    elseif hasShort then
        return self.luaxiantuJcardShort
    elseif hasLight then
        return self.luaxiantuJcardLight
    end
end
sgs.ai_skill_exchange.luaxiantu = function(self, pattern, max_num, min_num, expand_pile)
    local room = self.player:getRoom()
    local current = room:getCurrent()
    local hasCross = false
    local cardsGive = {}
    local hecards = self.player:getCards("he")
    if current:hasShownSkill("paoxiao") or (current:getWeapon() and current:getWeapon():objectName() == "Crossbow") then 
        hasCross = true
    end
    if not hasCross then
        for _, c in sgs.qlist(hecards) do
            if c:isKindOf("Crossbow") then
                table.insert(cardsGive, c:getId())
                break
            end
        end
    end
    if current:hasShownSkill("jili") then
        for _, c in sgs.qlist(hecards) do
            if c:getTypeId() == sgs.Card_TypeEquip then
                table.insert(cardsGive, c:getId())
            end
            if #cardsGive == 2 then return cardsGive end
        end
    end
    if current:hasShownSkill("jizhi") then
        for _, c in sgs.qlist(hecards) do
            if c:isNDTrick() and not c:isKindOf("ImperialOrder") then
                table.insert(cardsGive, c:getId())
            end
            if #cardsGive == 2 then return cardsGive end
        end
    end
    if self:getCardsNum("Slash") > 0 then
        for _, c in sgs.qlist(hecards) do
            if c:isKindOf("Slash") then
                table.insert(cardsGive, c:getId())
            end
            if #cardsGive == 2 then return cardsGive end
        end
    end
    self:sortByUseValue(hecards)
    hecards = sgs.QList2Table(hecards)
    for i = 1, 2 do
        table.insert(cardsGive, hecards[i])
        if #cardsGive == 2 then return cardsGive end
    end
end

sgs.ai_skill_use["@@luaqiangzhiUse"] = function(self, prompt)
    local use = self.player:getTag("luaqiangzhiStCard"):toCardUse()
    assert(use)
    local viewcard = use.card
    local hcards = self.player:getCards("h")
    local room = self.player:getRoom()
    hcards = sgs.QList2Table(hcards)
    self:sortByKeepValue(hcards)
    local suit = hcards[1]:getSuitString()
	local number = hcards[1]:getNumberString()
	local card_id = hcards[1]:getEffectiveId()
    local card_str = (viewcard:getEffectName() .. ":luaqiangzhi[%s:%s]=%d&luaqiangzhi"):format(suit, number, card_id)
    if viewcard:isKindOf("AwaitExhausted") or viewcard:isKindOf("ExNihilo") then
        return card_str
    elseif viewcard:isKindOf("Peach") and self.player:getLostHp() > 0 and self.player:canRecover() then
        return card_str
    elseif viewcard:isKindOf("BefriendAttacking") then
        local targets = room:getOtherPlayers(self.player)
        room:sortByActionOrder(targets)
        for _, p in sgs.qlist(targets) do
            if self.player:hasShownOneGeneral() and self:isFriend(p) and not self.player:isFriendWith(p) then
                return card_str .. "->" .. p:objectName()
            end
        end
        local current = room:getCurrent()
        if not self.player:isFriendWith(current) and self:getOverflow(current) > 0 and not current:hasShownSkill("zhiwei") then
            return card_str .. "->" .. current:objectName()
        end
        for i = targets:length() - 1, 0, -1 do
            local p = targets:at(i)
            if self:willSkipPlayPhase(p) and not p:hasShownSkills("luajuxian|hongyan|guicai|fudi|zhendu|shejian") and not self.player:isFriendWith(p) then
                return card_str .. "->" .. p:objectName()
            end
        end
        for i = targets:length() - 1, 0, -1 do
            local p = targets:at(i)
            if not p:hasShownSkills("luajuxian|hongyan|fudi|zhendu|shejian|paoxiao|jizhi|yusui|liuli") and not self.player:isFriendWith(p) then
                return card_str .. "->" .. p:objectName()
            end
        end
    elseif viewcard:isKindOf("SavageAssault") or viewcard:isKindOf("ArcheryAttack") then
        for _, p in pairs(self.friends_noself) do
            if self.player:isFriendWith(p) and self:trickIsEffective(card, p, self.player) then
                if p:getHp() == 1 and (self:getCardsNum("Peach") + self.player:getMark("@companion") <= 0) then
                    return ""
                end
            end
        end
        return card_str
    elseif viewcard:isKindOf("Duel") then
        self:sort(self.enemies, "hp")
        for _, p in pairs(self.enemies) do
            if self:trickIsEffective(viewcard, p, self.player) and p:getHandcardNum() <= 2 then
                return card_str .. "->" .. p:objectName()
            end
        end
    elseif viewcard:isKindOf("BurningCamps") and not self:isFriend(self.player:getNextAlive()) then
        return card_str
    elseif viewcard:isKindOf("Slash") then
        self:sort(self.enemies, "defenseSlash")
        for _, p in pairs(self.enemies) do
            if self.player:canSlash(p, true) and self:slashIsEffective(viewcard, p, self.player) then
                return card_str .. "->" .. p:objectName()
            end
        end
    end
    return ""
end

--吕岱
sgs.ai_skill_invoke.luaqinguo = function(self, data)
    if self.player:getEquips():length() == self.player:getHandcardNum() then
        return true
    else
        for _, p in sgs.qlist(self.room:getOtherPlayers(self.player)) do
            if self.player:canSlash(p, true) and not self.player:isFriendWith(p) then
                return true
            end
        end
    end
    return false
end
sgs.ai_skill_playerchosen.luaqinguo = sgs.ai_skill_playerchosen.luaqinzheng

--陆逊
sgs.ai_skill_invoke.jieqianxun = function(self, data)
    local effect = data:toCardEffect()
    local card = effect.card
    local source = effect.from
    local hcards = self.player:getCards("h")
    local hasDenfense = false
    local yuanshu = sgs.findPlayerByShownSkillName("weidi")
	if yuanshu and self:isEnemy(yuanshu) and yuanshu:getPhase() <= sgs.Player_Play and not yuanshu:hasUsed("WeidiCard") then
		if card:isKindOf("Snatch") and hcards:length() == 1 and self.player:getEquips():isEmpty() then
            return true
        end
        return false
	end
    if self:getCardsNum("Jink") > 0 or self:getCardsNum("Peach") > 0 or self:getCardsNum("Analeptic") > 0 then
        hasDenfense = true
    end
    if self:willSkipPlayPhase() then
        return true
    end
    if self:isFriend(source) then
        return true
    elseif not self:isWeak() or (self:isWeak() and not hasDenfense) then
        if (card:isKindOf("Snatch") and (self.player:getEquips():isEmpty() or self.player:getEquips():length() > 1)) or
        card:isKindOf("FireAttack") then
            self.room:setPlayerFlag(self.player, "jieqianxunNoself")
        end
        return true
    end
    return false
end
sgs.ai_skill_playerchosen.jieqianxun = function(self, targets, max_num, min_num)
    local yuanshu = sgs.findPlayerByShownSkillName("weidi")
	if yuanshu and self:isEnemy(yuanshu) and yuanshu:getPhase() <= sgs.Player_Play and not yuanshu:hasUsed("WeidiCard") then
        return {}
    end
    self.room:sortByActionOrder(targets)
    local drawtargets = {}
    for _, p in sgs.qlist(targets) do
        if (self.player:isFriendWith(p) or self.player:willBeFriendWith(p)) and not self:needKongcheng(p) then
            if self.player:objectName() == p:objectName() and self.player:hasFlag("jieqianxunNoself") then
                self.room:setPlayerFlag(self.player, "-jieqianxunNoself")
                continue
            end
            table.insert(drawtargets, p)
        end
        if #drawtargets >= max_num then
            return drawtargets
        end
    end
    if #drawtargets < max_num then
        for _, p in pairs(self.friends_noself) do
            if self:isFriend(p) and not table.contains(drawtargets, p) and not self:needKongcheng(p) then
                table.insert(drawtargets, p)
            end
            if #drawtargets >= max_num then
                break
            end
        end
    end
    if #drawtargets > 0 then
        return drawtargets
    end
    return {}
end

--步骘
sgs.ai_skill_playerchosen.luahongde = sgs.ai_skill_playerchosen.jieshushen

local luadingpan_skill = {}
luadingpan_skill.name = "luadingpan"
table.insert(sgs.ai_skills, luadingpan_skill)
luadingpan_skill.getTurnUseCard = function(self)
    local x = getKingdoms(self.player, false) - 1 --不包含自己的势力
    if self.player:getMark("luadingpanTimes") >= x then return false end
    local room = self.player:getRoom()
    local targets = room:getAlivePlayers()
    local targetslist = {}
    local card_str = "#luadingpanCard:.:&luadingpan"
    for _, p in sgs.qlist(targets) do
        if not p:getEquips():isEmpty() then
            table.insert(targetslist, p)
        end
    end
    for _, p in pairs(targetslist) do
        if self.player:isFriendWith(p) and p:hasShownSkill(sgs.lose_equip_skill) then
            if p:getEquips():length() == 1 and (p:getArmor() or p:getDefensiveHorse() or p:getSpecialHorse() or
            p:getTreasure():objectName() == "JadeSeal") then
                continue
            end
            self.luadingpanTarget = p
            return sgs.Card_Parse(card_str)
        elseif not self:isFriend(p) and p:getArmor() == "PeaceSpell" and not p:hasShownSkill("wendao") and not p:getHp() == 1 then
            self.luadingpanTarget = p
            return sgs.Card_Parse(card_str)
        end
    end
    for _, p in pairs(targetslist) do
        if not self:isFriend(p) and not p:hasShownSkill("paoxiao|zhendu|fudi|kuangcai|kanpo|jili") then
            self.luadingpanTarget = p
            return sgs.Card_Parse(card_str)
        end
    end
end
sgs.ai_skill_use_func["#luadingpanCard"] = function(card, use, self)
    use.card = card
    if self.luadingpanTarget and use.to then
        use.to:append(self.luadingpanTarget)
    end
end
sgs.ai_use_priority.luadingpanCard = 2.8
sgs.ai_skill_choice["luadingpan"] = function(self, choices)
    if self.player:hasSkill("jili") and self.player:getHp() > 2 and not (self.player:getArmor() and
    self.player:getArmor():objectName() == "PeaceSpell") then
        return "luadingpanGet"
    elseif self.player:hasSkill(sgs.masochism_skill) and self.player:getHp() > 2 or (self.player:getHp() > 1 and
    self:getCardsNum("Peach") > 0) then
        return "luadingpanGet"
    end
    return "luadingpanDiscard"
end

--周泰
sgs.ai_skill_choice.jiefenji = function(self, choices, data)
    local target = data:toPlayer()
    local len = self.player:getPile("scars"):length()
    local yuanshu = sgs.findPlayerByShownSkillName("weidi")
	if yuanshu and self:isEnemy(yuanshu) and yuanshu:getPhase() <= sgs.Player_Play and not 
    yuanshu:hasUsed("WeidiCard") then return false end
    if self.player:isRemoved() and self.player:isFriendWith(target) then
        return "yes"
    end
    if (self.player:isFriendWith(target) or self.player:willBeFriendWith(target)) and (len < 3 or self.player:getHp() > 2) then
        if target:getWeapon() and target:getWeapon():objectName() == "Crossbow" then
            return "yes"
        elseif target:hasShownSkills("tianxiang|liuli|xiaoji|kurou|tianyi") then
            return "yes"
        elseif self:isWeak(target) then
            return "yes"
        end
    end
    return "no"
end

sgs.ai_skill_invoke.jiebuqu = sgs.ai_skill_invoke.buqu
sgs.ai_skill_exchange["jiebuqu"] = function(self, pattern, max_num, min_num, expand_pile)
    local card_ids = self.player:getPile("scars")
    local hcards = self.player:getCards("h")
    local suitTable = {spade = false, club = false, diamond = false, heart = false}
    if not card_ids:isEmpty() then
        for _, cid in sgs.qlist(card_ids) do
            local card = sgs.Sanguosha:getCard(cid)
            local suit = card:getSuitString()
            suitTable[suit] = true
        end
    end
    local hc = sgs.QList2Table(hcards)
    self:sortByKeepValue(hc, false)
    for _, c in pairs(hc) do
        local suit = c:getSuitString()
        if not suitTable[suit] then
            return c:getEffectiveId()
        end
    end

    local c = hcards:at(0)
    return c:getEffectiveId()
end

--法正
sgs.ai_skill_use["@@luadingjungive"] = function(self, prompt)
    local room = self.player:getRoom()
    local targets = room:getOtherPlayers(self.player)
    room:sortByActionOrder(targets)
    local hcards = self.player:getCards("h")
    local toGive = {}
    local hasSlash, hasTrick = false, false
    for _, c in sgs.qlist(hcards) do
        if c:isKindOf("Slash") then
            hasSlash = true
        elseif c:getTypeId() == sgs.Card_TypeTrick and not (c:isKindOf("Lightning") or c:isKindOf("ImperialOrder")) then
            hasTrick = true
        end
        if hasSlash and hasTrick then
            break
        end
    end
    for _, p in sgs.qlist(targets) do
        if self.player:isFriendWith(p) and p:hasShownSkill("jizhi") and hasTrick then
            for _, c in sgs.qlist(hcards) do
                if c:getTypeId() == sgs.Card_TypeTrick and not (c:isKindOf("Lightning") or c:isKindOf("ImperialOrder")) then
                    table.insert(toGive, c:getId())
                    self.target2give = p
                end
                if #toGive == 2 then
                    break
                end
            end
        elseif self.player:isFriendWith(p) and p:hasShownSkills("paoxiao|tieqi") and hasSlash then
            for _, c in sgs.qlist(hcards) do
                if c:isKindOf("Slash") then
                    table.insert(toGive, c:getId())
                    self.target2give = p
                end
                if #toGive == 2 then
                    break
                end
            end
        else
            if self.player:isFriendWith(p) and (self:willSkipPlayPhase() or self:getOverflow() > 1) then
                hcards = sgs.QList2Table(hcards)
                self:sortByUseValue(hcards, true)
                Global_room:writeToConsole("pass222")
                for _, c in pairs(hcards) do
                    table.insert(toGive, c:getId())
                    if #toGive == 2 then
                        break
                    end
                end
                self.target2give = p
                break
            end
        end
    end
    if #toGive == 2 and self.target2give then
        return "#luadingjunCard:" .. table.concat(toGive, "+") .. ":&luadingjun->" .. self.target2give:objectName()
    end
    return ""
end
sgs.ai_skill_playerchosen.luadingjun = sgs.ai_skill_playerchosen.luaqinzheng
sgs.ai_skill_choice["luadingjun"] = function(self, choices, data)
    local target = data:toPlayer()
    local room = self.player:getRoom()
    local hcards = self.player:getCards("h")
    local toGive = {}
    local current = room:getCurrent()
    local hasSlash, hasTrick = false, false
    for _, c in sgs.qlist(hcards) do
        if c:isKindOf("Slash") then
            hasSlash = true
        elseif c:getTypeId() == sgs.Card_TypeTrick and not (c:isKindOf("Lightning") or c:isKindOf("ImperialOrder")) then
            hasTrick = true
        end
        if hasSlash and hasTrick then
            break
        end
    end
    if self.player:isFriendWith(current) or self.player:willBeFriendWith(current) then
        if current:hasShownSkill("jizhi") and hasTrick and not self:willSkipPlayPhase(current) then
            for _, c in sgs.qlist(hcards) do
                if c:getTypeId() == sgs.Card_TypeTrick and not (c:isKindOf("Lightning") or c:isKindOf("ImperialOrder")) then
                    table.insert(toGive, c:getEffectiveId())
                end
            end
        elseif current:hasShownSkill("paoxiao") and hasSlash and not self:willSkipPlayPhase(current) then
            for _, c in sgs.qlist(hcards) do
                if c:isKindOf("Slash") then
                    table.insert(toGive, c:getEffectiveId())
                end
            end
        end
    end
    if not self.player:isFriendWith(target) then
        if self.player:isFriendWith(current) or self.player:willBeFriendWith(current) then
            if target:hasArmorEffect("Vine") then
                return "fire_slash"
            else
                return "slash"
            end
        end
    end
    return "cancel"
end
sgs.ai_skill_exchange["luadingjun"] = function(self, pattern, max_num, min_num, expand_pile)
    local num = min_num or 0
    if num < 2 then num = 2 end --定军至少要还给法正两张手牌
    local cards = sgs.QList2Table(self.player:getCards("h"))
    local current = self.room:getCurrent()
    if self.player:isFriendWith(current) then
        self:sortByUseValue(cards)
    else
        self:sortByKeepValue(cards) --保留价值最低的排在前面
    end
    local toGive = {}
    for _, c in ipairs(cards) do
        table.insert(toGive, c:getEffectiveId())
        if #toGive >= num then break end
    end
    return toGive
end

sgs.ai_skill_invoke.luaenyuan = function(self, data)
    local damage = data:toDamage()
    local from = damage.from
    if self.player:isFriendWith(from) then
        return false
    end
    return true
end
sgs.ai_skill_cardask["@luaenyuan-give"] = function(self, data, pattern, target)
    local hcards = self.player:getCards("h")
    local isfriend = false
    if self.player:hasSkill("hongfa") and not self.player:getPile("heavenly_army"):isEmpty() then--君张角
        return ""
    end
    if target then
        if self.player:isFriendWith(target) then
            isfriend = true
        end
    else
        isfriend = (self.player:getActualGeneral1():getKingdom() == "shu")
    end
    hcards = sgs.QList2Table(hcards)
    self:sortByUseValue(hcards)
    for _, c in pairs(hcards) do
        if c:getSuitString() == "heart" then
            if (c:isKindOf("Peach") or c:isKindOf("Analeptic")) and isfriend then
                return c:toString()
            end
            if not c:isKindOf("Peach") and not c:isKindOf("Analeptic") then
                return c:toString()
            end
        end
    end
    return ""
end

--吴景
local diaogui_skill = {}
diaogui_skill.name = "diaogui27"
table.insert(sgs.ai_skills, diaogui_skill)
diaogui_skill.getTurnUseCard = function(self)
  if self.player:hasFlag("diaogui27used") then return end

  local equipcard
  if not equipcard and self.player:hasSkills(sgs.lose_equip_skill) and self.player:hasEquip() then
    local equip = self.player:getCards("e")
    equip = sgs.QList2Table(equip)
    self:sortByUseValue(equip, true)
    equipcard = equip[1]
  end
  if not equipcard then
    local cards = self.player:getCards("he")
    for _, id in sgs.qlist(self.player:getHandPile()) do
      cards:prepend(sgs.Sanguosha:getCard(id))
    end
    cards = sgs.QList2Table(cards)
    self:sortByUseValue(cards, true)
    equipcard = cards[1]
  end
  if equipcard then
    return sgs.Card_Parse("lure_tiger:diaogui27[no_suit:0]=" .. equipcard:getEffectiveId() .. "&diaogui27")
  end
end

--血色之玺
sgs.ai_skill_invoke["xuesezhixi"] = true

--天刑戮脊
sgs.weapon_range.tianxingluji = 3

--朱灵--
sgs.ai_skill_invoke.juejue27 = function(self, data)
    if self.player:hasFlag("juejueEvEnd") then
        return true
    elseif self.player:hasFlag("juejueEvStart") then
        local n = self:getOverflow()
        local selfhp = self.player:getHp() - 1
        if n > 0 then
            local targethp = {0, 0}
            for _, p in pairs(self.enemies) do
                if p:getHp() == 1 and self:damageIsEffective(p, sgs.DamageStruct_Normal) then
                    targethp[1] = targethp[1] + 1
                elseif p:getHp() == 2 then
                    targethp[2] = targethp[2] + 1
                end
            end

        end
        return false
    end
end

--文钦
local jinfa27_skill = {}
jinfa27_skill.name = "jinfa27"
table.insert(sgs.ai_skills, jinfa27_skill)
jinfa27_skill.getTurnUseCard = function(self)
    if self.player:hasUsed("#jinfa27Card") then return end
    if self.player:isKongcheng() then return end
    return sgs.Card_Parse("#jinfa27Card:.:&jinfa27")
end

sgs.ai_skill_use_func["#jinfa27Card"] = function(card, use, self)
    local targets = self:findPlayerToDiscard("he", false, sgs.Card_MethodGet, nil, true)
    local target
    self:sort(targets, "hp")
    for _, p in ipairs(targets) do
        if not self:isFriend(p) then
            target = p
            break
        end
    end
    if target then
        local hcards = self.player:getCards("h")
        hcards = sgs.QList2Table(hcards)
        table.sort(hcards, function(a, b) return a:getNumber() < b:getNumber() end)
        if target:getHp() <= 2 and self:damageIsEffective(target, sgs.DamageStruct_Normal) then
            if not target:hasShownSkill("tianxiang") or (target:hasShownSkill("tianxiang") and target:getHandcardNum() <= 2
            and (not target:hasShownSkill("diancai") or (target:hasShownSkill("diancai") and target:getMark("GlobalLoseCardCount")
            >= target:getHp()))) then
                for _, c in pairs(hcards) do
                    if c:getSuitString() == "spade" and c:getNumber() < 6 then
                        use.card = c
                        break
                    end
                end
                
            end
        else
            use.card = card
        end
        if use.to then
            use.to:append(target)
        end
    end
end
function sgs.ai_skill_pindian.jinfa27(minusecard, self, requestor)
    local hcards = self.player:getCards("h")
    hcards = sgs.QList2Table(hcards)
    local target = requestor
    table.sort(hcards, function(a, b) return a:getNumber() < b:getNumber() end)
    if target:getHp() <= 2 and self:damageIsEffective(target, sgs.DamageStruct_Normal) then
        if not target:hasShownSkill("tianxiang") or (target:hasShownSkill("tianxiang") and target:getHandcardNum() <= 2) then
            for _, c in pairs(hcards) do
                if c:getSuitString() == "spade" and c:getNumber() < 6 then
                    return c
                end
            end
        end
    else
        local maxcard = self:getMaxNumberCard()
        return (maxcard:getNumber() < 6 and minusecard or maxcard)
    end
end
sgs.ai_use_priority.Jinfa27Card = 4.2--顺之后

--许攸
local shicai27_skill = {}
shicai27_skill.name = "shicai27"
table.insert(sgs.ai_skills, shicai27_skill)
shicai27_skill.getTurnUseCard = function(self)
    if self.player:getMark("shicai27_type_" .. sgs.Card_TypeBasic) > 0 and self.player:getMark("shicai27_type_" .. sgs.Card_TypeTrick)
    > 0 and self.player:getMark("shicai27_type_" .. sgs.Card_TypeEquip) > 0 then
        return
    end
    if self.player:isNude() then return end
    local haskongcheng = false
    for _, c in sgs.qlist(self.room:getOtherPlayers(self.player)) do
        if c:isKongcheng() then
            haskongcheng = true
            break
        end
    end
    if not haskongcheng then
        return
    end
    return sgs.Card_Parse("#shicai27Card:.:&shicai27")
end

sgs.ai_skill_use_func["#shicai27Card"] = function(card, use, self)
    local targets = self.room:getOtherPlayers(self.player)
    targets = sgs.QList2Table(targets)
    self:sort(targets, "handcard")
    local firsttarget, secondtarget
    for _, p in ipairs(targets) do
        if p:isKongcheng() then
            if self.player:isFriendWith(p) then
                firsttarget = p
                break
            elseif not (p:hasArmorEffect("PeaceSpell") or p:hasArmorEffect("IronArmor")) and self:damageIsEffective(p, sgs.DamageStruct_Fire)
            and not p:hasShownSkills("tianxiang|shejian|jijiu") then
                secondtarget = p
            end
        else
            break
        end
    end
    if firsttarget or secondtarget then
        local hecards= self.player:getCards("he")
        hecards = sgs.QList2Table(hecards)
        if firsttarget then
            self:sortByKeepValue(hecards, true)
            for _, c in ipairs(hecards) do
                if self.player:getMark("shicai27_type_" .. c:getTypeId()) == 0 then
                    use.card = c
                    if use.to then
                        use.to:append(firsttarget)
                        break
                    end
                end
            end
        elseif secondtarget then
            self:sortByUseValue(hecards)
            for _, c in ipairs(hecards) do
                if not c:isKindOf("Peach") and not c:isKindOf("Analeptic") and not c:isKindOf("Nullification") then
                    if self.player:getMark("shicai27_type_" .. c:getTypeId()) == 0 then
                        use.card = c
                        if use.to then
                            use.to:append(secondtarget)
                            break
                        end
                    end
                end
            end
        end
    end
end
sgs.ai_use_priority.shicai27Card = 3.2

local chenglve27_skill = {}
chenglve27_skill.name = "chenglve27"
table.insert(sgs.ai_skills, chenglve27_skill)
chenglve27_skill.getTurnUseCard = function(self)
    local hcards = self.player:getCards("h")
    hcards = sgs.QList2Table(hcards)
    local isBasic = {}
    self:sortByKeepValue(hcards)
    for _, c in pairs(hcards) do
        if c:getTypeId() == sgs.Card_TypeBasic then
            table.insert(isBasic, c)
        end
    end
    if #isBasic <= 0 then return end
    local suit = isBasic[1]:getSuitString()
    local number = isBasic[1]:getNumberString()
    local card_id = isBasic[1]:getEffectiveId()
    local card_str = ("fire_attack:chenglve27[%s:%s]=%d&%s"):format(suit, number, card_id, "chenglve27")
    local skillcard = sgs.Card_Parse(card_str)
	assert(skillcard)
	return skillcard
end

sgs.ai_view_as.chenglve27 = function(card, player, card_place)
    local suit = card:getSuitString()
	local number = card:getNumberString()
	local card_id = card:getEffectiveId()
    if card:getTypeId() == sgs.Card_TypeBasic then
        return ("fire_attack:chenglve27[%s:%s]=%d&%s"):format(suit, number, card_id, "chenglve27")
    end
end

--唐咨
local xingzhao27_skill = {}
xingzhao27_skill.name = "xingzhao27"
table.insert(sgs.ai_skills, xingzhao27_skill)
xingzhao27_skill.getTurnUseCard = function(self)
    if self.player:hasUsed("#xingzhao27Card") then return end
    return sgs.Card_Parse("#xingzhao27Card:.:&xingzhao27")
end

sgs.ai_skill_use_func["#xingzhao27Card"] = function(card, use, self)
    self:sort(self.enemies, "hp")
    local target
    for _, p in ipairs(self.enemies) do
        if self:damageIsEffective(p, sgs.DamageStruct_Normal) then
            if p:hasShownSkill("tianxiang") and getKnownCard(p, self.player, "heart", false) == 0 then
                target = p
                break
            elseif p:getEquips():length() <= 0 then
                target = p
                break
            elseif p:getEquips():length() > 1 and p:getHp() <= 1 then
                target = p
                break
            elseif p:getEquips():length() > 0 and not p:hasShownSkills(sgs.lose_equip_skill) then
                target = p
                break
            end
        end
    end
    if target then
        use.card = card
        if use.to then
            use.to:append(target)
        end
    end
end

sgs.ai_skill_exchange.xingzhao27 = function(self, pattern, max_num, min_num, expand_pile)
    local ecards = self.player:getCards("e")
    ecards = sgs.QList2Table(ecards)
    local seletedequip = {}
    if #ecards > 0 then
        self:sortByUsePriority(ecards)
        for _, c in ipairs(ecards) do
            table.insert(seletedequip, c:getEffectiveId())
            if #seletedequip == 2 then break end
        end
    end
    return seletedequip
end

--孟达
sgs.ai_skill_invoke.qiuan27 = function(self, data)
    local damage = data:toDamage()
    local harm = damage.damage
    local card = damage.card
    local ids = self.room:getCardIdsOnTable(card)
    if ids:length() == 1 and card:getSkillName() == "" then
        if card:isKindOf("ArcheryAttack") or card:isKindOf("SavageAssault") then
            for _, p in sgs.qlist(self.room:getOtherPlayers(self.player)) do
                if not self:isFriend(p) and self:trickIsEffective(card, p, self.player) then
                    return true
                end
            end
        elseif card:isKindOf("FireAttack") and self.player:getHandcardNum() > 3 then
            for _, p in sgs.qlist(self.room:getOtherPlayers(self.player)) do
                if not self:isFriend(p) and self:trickIsEffective(card, p, self.player) then
                    return true
                end
            end
        elseif card:isKindOf("BurningCamps") and not self.player:isFriendWith(self.player:getNextAlive()) and not
        (self.player:getNextAlive():hasArmorEffect("PeaceSpell") or self.player:getNextAlive():hasArmorEffect("IronArmor")) then
            if self:trickIsEffective(card, self.player:getNextAlive(), self.player) then
                return true
            end
        elseif card:isKindOf("Slash") and harm > 1 and not self.player:hasArmorEffect("SilverLion") then
            return true
        elseif card:isKindOf("Duel") then
            return true
        end
    end
end
sgs.ai_skill_use["@@liangfan27"] = function(self, prompt)
    local card_ids = self.player:getPile("letter27")
    local card = sgs.Sanguosha:getCard(card_ids:first())
    local suit = card:getSuitString()
	local number = card:getNumberString()
	local card_id = card:getEffectiveId()
    local card_str = (card:getEffectName() .. ":liangfan27[%s:%s]=%d&liangfan27"):format(suit, number, card_id)
    if card:isKindOf("FireAttack") then
        self:sort(self.enemies, "hp")
        for _, p in ipairs(self.enemies) do
            if self:trickIsEffective(card, p, self.player) and not p:isKongcheng() then
                return card_str .. "->" .. p:objectName()
            end
        end
    elseif card:isKindOf("Slash") then
        self:sort(self.enemies, "defenseSlash")
        for _, p in ipairs(self.enemies) do
            if self.player:canSlash(p, true) and self:slashIsEffective(card, p, self.player) then
                return card_str .. "->" .. p:objectName()
            end
        end
    elseif card:isKindOf("Duel") then
        self:sort(self.enemies, "hp")
        for _, p in ipairs(self.enemies) do
            if self:trickIsEffective(card, p, self.player) and p:getHandcardNum() <= 2 then
                return card_str .. "->" .. p:objectName()
            end
        end
    else
        return card_str
    end
end
sgs.ai_skill_invoke["liangfan27"] = function(self, data)
    local damage = data:toDamage()
    if self.player:isFriendWith(damage.to) then
        if damage.to:getHandcardNum() < 3 and not damage.to:hasTreasure("LuminousPearl") then
            return false
        end
    elseif not self:isFriend(damage.to) and damage.to:isKongcheng() and not damage.to:getEquips():isEmpty() and
    damage.to:hasShownSkill(sgs.lose_equip_skill) then
        return false
    end
    return true
end
sgs.ai_skill_cardchosen["liangfan27"] = function(self, who, flags, method, disable_list)
    if who:hasTreasure("LuminousPearl") then
        return who:getTreasure():getId()
    end
    return self:askForCardChosen(who, flags, "liangfan27", method, disable_list)
end

--张鲁
sgs.ai_skill_invoke.midao27 = function(self, data)
    local damage = data:toDamage()
    local to = damage.to
    if self.player:isFriendWith(to) and to:isChained() then
        return false
    elseif to:hasShownSkill("tianxiang") and getKnownCard(to, self.player, "heart", false) > 0 then
        return false
    end
    return true
end

sgs.ai_skill_choice["midao27"] = function(self, choices, data)
    local damage = data:toDamage()
    local to = damage.to
    local from = damage.from
    local nature = damage.nature
    if self:damageIsEffective(to, nature, from) then
        if not self:isFriend(to) then
            if to:hasArmorEffect("SilverLion") then
                return "draw"
            else
                return "damage"
            end
        else
            if self.player:isFriendWith(to) and to:isChained() then
                local friendchain = 1
                local enemychain = 0
                for _, p in sgs.qlist(self.room:getOtherPlayers(to)) do
                    if self.player:isFriendWith(p) and p:isChained() then
                        friendchain = friendchain + 1
                    elseif not self:isFriend(p) and p:isChained() then
                        enemychain = enemychain + 1
                    end
                end
                if friendchain >= enemychain then
                    return "draw"
                else
                    return "damage"
                end
            end
        end
    end
    return "draw"
end

--刘琦
sgs.ai_skill_invoke.tunjiang27 = true
sgs.ai_skill_playerchosen.wenji27 = sgs.ai_skill_playerchosen.wenji
sgs.ai_skill_exchange["wenji27"] = sgs.ai_skill_exchange["wenji_give"]

--彭漾
sgs.ai_skill_invoke.tongling27 = function(self, data)
    --[[local damage = data:toDamage()
    local to = damage.to
    local slash = sgs.cloneCard("slash")
        if self:slashIsEffective(slash, to) and not self:isFriend(to) then
            if to:getArmor() and to:getArmor():objectName() == "Vine" then
                if self.player:getWeapon() and (self.player:getWeapon():objectName() == "Fan" or 
                self.player:getWeapon():objectName() == "QinggangSword") then
                    return true
                end
            end
        end]]
    return true
end
sgs.ai_skill_use["@@tonglingSlash"] = function(self, prompt)
    local card_ids = self.player:getPile("tongling27_slashes")
    return "#tongling27Card:" .. card_ids:first() .. ":&tongling27"
end
sgs.ai_skill_playerchosen.jinxian27 = function(self, targets)
    local harmtargets = {}
    for _, p in sgs.qlist(targets) do
        if not self:isFriend(p) then
            table.insert(harmtargets, p)
        end
    end
    return harmtargets
end

--曹洪
sgs.ai_skill_choice["kangkai27"] = function(self, choices, data)
    local target = data:toPlayer()
    local yuanshu = sgs.findPlayerByShownSkillName("weidi")
	if yuanshu and self:isEnemy(yuanshu) and yuanshu:getPhase() <= sgs.Player_Play and not 
    yuanshu:hasUsed("WeidiCard") and not self.player:isKongcheng() then return "no" end
    if self.player:isFriendWith(target) then
        return "yes"
    end
    return "no"
end

--护援：在已有的“被调虎离山移出”状态下，沿座次取下一个仍在场的角色（与 getNextAlive(1,true)/getLastAlive(1,true) 一致）
local function huanyuanNew_ringStep(player, forward, skip)
    local cur = player
    while true do
        if forward then
            cur = cur:getNextAlive(1)
        else
            cur = cur:getLastAlive(1)
        end
        if cur == player then return nil end
        if not skip[cur:objectName()] then return cur end
    end
end

local function huanyuanNew_aliveCount(room, skip)
    local count = 0
    for _, p in sgs.qlist(room:getAlivePlayers()) do
        if not p:isRemoved() and not skip[p:objectName()] then
            count = count + 1
        end
    end
    return count
end

local function huanyuanNew_ringDistance(player, other, skip)
    local steps, cur = 0, player
    while true do
        cur = huanyuanNew_ringStep(cur, true, skip)
        if not cur then return nil end
        steps = steps + 1
        if cur == other then return steps end
    end
end

--模拟 skip 中的角色本回合被调虎离山离场后的 Player::distanceTo
local function huanyuanNew_distanceAfter(room, a, b, skip)
    if a == b then return 0 end
    if skip[a:objectName()] or skip[b:objectName()] or a:isRemoved() or b:isRemoved() then
        return -1
    end
    local total = huanyuanNew_aliveCount(room, skip)
    local right = huanyuanNew_ringDistance(a, b, skip)
    if not right then return -1 end
    local distance = math.min(right, total - right)
    --保留马、技能等距离修正
    local totalNow = huanyuanNew_aliveCount(room, {})
    local rightNow = huanyuanNew_ringDistance(a, b, {})
    if rightNow then
        distance = distance + a:distanceTo(b) - math.min(rightNow, totalNow - rightNow)
    end
    if distance < 1 then distance = 1 end
    return distance
end

--模拟 skip 中的角色离场后，start 是否与 h 同队列（即 ServerPlayer::inFormationRalation）
local function huanyuanNew_inFormationAfter(start, h, skip)
    if skip[start:objectName()] or skip[h:objectName()] then return false end
    if start:isRemoved() or h:isRemoved() then return false end
    if not start:isFriendWith(h) then return false end
    if start == h then
        for _, forward in ipairs({true, false}) do
            local cur = huanyuanNew_ringStep(start, forward, skip)
            if cur and start:isFriendWith(cur) then return true end
        end
        return false
    end
    for _, forward in ipairs({true, false}) do
        local cur = start
        while true do
            cur = huanyuanNew_ringStep(cur, forward, skip)
            if not cur then break end
            if not start:isFriendWith(cur) then break end
            if cur == h then return true end
        end
    end
    return false
end

--模拟 skip 中的角色离场后，target 成为【杀】目标时能否触发慷忾（#heyi27-kangkai）
local function huanyuanNew_kangkaiReady(room, target, skip)
    if room:alivePlayerCount() < 4 then return false end
    if skip[target:objectName()] or target:isRemoved() then return false end
    local heyi_owners = {}
    for _, h in sgs.qlist(room:findPlayersBySkillName("heyi27")) do
        if h:isAlive() and not h:isRemoved() and not skip[h:objectName()]
            and h:hasShownSkill("heyi27") then
            table.insert(heyi_owners, h)
        end
    end
    if #heyi_owners == 0 then return false end
    for _, owner in sgs.qlist(room:getAlivePlayers()) do
        if owner:isAlive() and not owner:isRemoved() and not skip[owner:objectName()]
            and huanyuanNew_distanceAfter(room, owner, target, skip) <= 1 then
            for _, h in ipairs(heyi_owners) do
                if huanyuanNew_inFormationAfter(owner, h, skip) then
                    return true
                end
            end
        end
    end
    return false
end

--护援AI：若杀的目标包含队友，检查是否需要调虎离山（至多两人）使慷忾可触发；需要则调走，否则不发动
sgs.ai_skill_use["@@huanyuanNew"] = function(self, prompt)
    local target_name = prompt and string.match(prompt, "^@huanyuanNew%-use:(.+)$")
    if not target_name then return "." end
    local room, me = self.room, self.player
    local target
    for _, p in sgs.qlist(room:getAlivePlayers()) do
        if p:objectName() == target_name then
            target = p
            break
        end
    end
    if not (target and target:isAlive() and self:isFriend(target)) then return "." end

    --已经可以触发慷忾，无需发动
    if huanyuanNew_kangkaiReady(room, target, {}) then return "." end

    local current = room:getCurrent()
    local cards = sgs.QList2Table(me:getCards("he"))
    if #cards == 0 then return "." end
    self:sortByUseValue(cards, true)

    for _, subcard in ipairs(cards) do
        local lure = sgs.cloneCard("lure_tiger", subcard:getSuit(), subcard:getNumber())
        lure:deleteLater()

        local candidates, enemies = {}, {}
        for _, p in sgs.qlist(room:getAlivePlayers()) do
            if p ~= me and p ~= current and p:isAlive() and not p:isRemoved()
                and not me:isFriendWith(p) then
                local players = sgs.PlayerList()
                if lure:targetFilter(players, p, me)
                    and not me:isProhibited(p, lure)
                    and self:trickIsEffective(lure, p, me) then
                    if self:isEnemy(p) then
                        table.insert(enemies, p)
                    else
                        table.insert(candidates, p)
                    end
                end
            end
        end
        for _, p in ipairs(candidates) do table.insert(enemies, p) end
        candidates = enemies

        local chosen
        for _, p in ipairs(candidates) do
            if huanyuanNew_kangkaiReady(room, target, {[p:objectName()] = true}) then
                chosen = {p}
                break
            end
        end
        if not chosen then
            for i = 1, #candidates - 1 do
                for j = i + 1, #candidates do
                    local p1, p2 = candidates[i], candidates[j]
                    local skip = {[p1:objectName()] = true, [p2:objectName()] = true}
                    if huanyuanNew_kangkaiReady(room, target, skip) then
                        chosen = {p1, p2}
                        break
                    end
                end
                if chosen then break end
            end
        end

        local result
        if chosen then
            local names = {}
            for _, p in ipairs(chosen) do table.insert(names, p:objectName()) end
            result = ("lure_tiger:huanyuanNew[to_be_decided:%d]=%d&huanyuanNew->%s"):format(
                subcard:getNumber(), subcard:getEffectiveId(), table.concat(names, "+"))
        end
        lure:deleteLater()
        if result then return result end
    end
    return "."
end

--乐进
sgs.ai_skill_cardask["@xiaoguo27"] = function(self, data, pattern, target)
    if target then
        local hcards = self.player:getCards("h")
        hcards = sgs.QList2Table(hcards)
        self:sortByKeepValue(hcards)
        local c
        for _, h in pairs(hcards) do
            if not h:isKindOf("Peach") then
                c = h
            end
        end
        if not c then return "." end
        if not self:isFriend(target) and self:damageIsEffective(target, sgs.DamageStruct_Normal) then
            if target:hasShownSkill("congjian") and not target:hasArmorEffect("SilverLion") then
                return c:toString()
            elseif not target:canRecover() then
                return c:toString()
            elseif target:getHp() <= 2 and not target:hasArmorEffect("SilverLion") then
                if not target:hasShownSkill("tianxiang") or (target:hasShownSkill("tianxiang") and
                target:getHandcardNum() <= 2) then
                    return c:toString()
                end
            end
        elseif (self:isFriend(target) or self.player:willBeFriendWith(target)) and self:damageIsEffective(target, sgs.DamageStruct_Normal)
        and target:getHp() >= 2 then
            if target:hasShownSkills("wangxi|fangzhu|fangzhu_lordcaopi|yiji") then
                return c:toString()
            elseif self.player:hasShownSkill("wanggui") and not self.player:hasFlag("WangguiUsed") then
                return c:toString()
            elseif target:hasShownSkill("wanggui") and not target:hasFlag("WangguiUsed") then
                return c:toString()
            elseif target:hasShownSkill("shangshi") and not target:isNude() then
                return c:toString()
            end
        end
    end
    return "."
end
sgs.ai_skill_cardask["@xiaoguo27-discard"] = function(self, data, pattern, target)
    local ecards = self.player:getCards("e")
    ecards = sgs.QList2Table(ecards)
    if #ecards > 0 and self.player:canRecover() and self.player:isWounded() then
        self:sortByKeepValue(ecards)
        for _, e in pairs(ecards) do
            if not e:isKindOf("siming") then
                if (e:isKindOf("PeaceSpell") and self.player:getHp() == 1) or not e:isKindOf("PeaceSpell") then
                    return e:toString()
                elseif e:isKindOf("SilverLion") and self.player:getLostHp() > 1 then
                    return e:toString()
                end
            end
        end
    end
    return ""
end

--卞夫人
sgs.ai_skill_exchange["@wanwei27"] = function(self, pattern, max_num, min_num, expand_pile)
    local target = self.player:getTag("wanwei27_target"):toPlayer()
    if target and target:canRecover() then
        local hp = target:getHp()
        local needhp = 1 - hp
        local peach = math.min(self:getCardsNum("Peach") + self:getCardsNum("Analeptic"), 3)
        local current = self.room:getCurrent()
        if not current:hasShownSkill("wansha") then
            peach = peach + self.player:getMark("@companion") + target:getMark("@companion")
        end
        if peach >= needhp then
            local hecards = self.player:getCards("he")
            hecards = sgs.QList2Table(hecards)
            self:sortByKeepValue(hecards, true)
            local toGive = {}
            for _, h in pairs(hecards) do
                if h:isKindOf("Peach") or h:isKindOf("Analeptic") then
                    table.insert(toGive, h:getEffectiveId())
                end
                if #toGive == 3 then
                    return toGive
                end
            end
            if #toGive < 3 then
                for _, h in pairs(hecards) do
                    if not (h:isKindOf("Peach") or h:isKindOf("Analeptic") or h:isKindOf("siming") or h:isKindOf("JadeSeal")
                    or h:isKindOf("xuesezhixi") or (h:isKindOf("PeaceSpell") and self.player:getHp() > 1)) then
                        table.insert(toGive, h:getEffectiveId())
                    end
                    if #toGive == 3 then
                        return toGive
                    end
                end
            end
            return toGive
        end
    end
    return {}
end

--苏飞
sgs.ai_skill_invoke.lianpian27 = function(self, data)
    local maxhp = self.player:getMaxHp()
    local hnum = self.player:getHandcardNum()
    if maxhp - hnum > 2 and not self.player:hasSkills("yingzi|yingzi_sunce|haoshi") and not self.player:hasTreasure("JadeSeal")
    and not self.player:hasTreasure("xuesezhixi") then
        local sunquan = self.room:getLord("wu")
        if not (sunquan and self.player:getActualGeneral1():getKingdom() == "wu") then return true end
    end
    return false
end