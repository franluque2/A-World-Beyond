--A Small World at the Beach
Duel.LoadScript("wb_aux.lua")
local s,id=GetID()
function s.initial_effect(c)

	aux.AddSkillProcedure(c,2,false,nil,nil)
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_STARTUP)
	e1:SetCountLimit(1)
	e1:SetRange(0x5f)
	e1:SetLabel(0)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
end


function s.op(e,tp,eg,ep,ev,re,r,rp)

	if e:GetLabel()==0 then

        local c=e:GetHandler()

		local wasgoingsecond = Duel.IsTurnPlayer(tp) and 0 or 1

        local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
		e1:SetCondition(s.flipcon)
        e1:SetCountLimit(1)
		e1:SetOperation(s.flipop)
		Duel.RegisterEffect(e1,tp)
        e:SetLabel(1)


        local e2=Effect.CreateEffect(c)
        e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
        e2:SetCode(EVENT_REMOVE)
        e2:SetLabel(wasgoingsecond)
        e2:SetCondition(s.addcon)
        e2:SetOperation(s.addop)
        Duel.RegisterEffect(e2,tp)
    end
end


function s.flipcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetCurrentChain()==0 and Duel.GetTurnCount()==1
end
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SKILL_FLIP,tp,id|(1<<32))
	Duel.Hint(HINT_CARD,tp,id)
end

function s.singleprop(c,d, goingsecond)
	local ct=0
	if c:IsRace(d:GetRace()) then ct=ct+1 end
	if c:IsAttribute(d:GetAttribute()) then ct=ct+1 end
	if c:IsLevel(d:GetLevel()) then ct=ct+1 end
	if c:IsAttack(d:GetTextAttack()) and d:IsAttack(c:GetTextAttack()) then ct=ct+1 end
	if c:IsDefense(d:GetTextDefense()) and d:IsDefense(c:GetTextDefense()) then ct=ct+1 end
	return ((not goingsecond) and (ct==1)) or (goingsecond and ct>0)
end

function s.thfilter(c,mc,goingsecond)
	return c:IsMonster() and c:IsAbleToHand() and s.singleprop(c,mc,goingsecond)
end
function s.banishfilter(c,tp,goingsecond)
	return c:IsMonster() and c:IsPublic() and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,c,c,goingsecond)
end

function s.addcon(e,tp,eg,ep,ev,re,r,rp)
	local goingsecond=e:GetLabel()==1
	return #eg==1 and eg:IsExists(s.banishfilter,1,nil,tp,goingsecond)
end

function s.addop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	local goingsecond=e:GetLabel()==1
	if tc and s.banishfilter(tc,tp,goingsecond) and Duel.SelectYesNo(tp, aux.Stringid(id, 0)) then
        Duel.Hint(HINT_CARD,tp,id)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,tc,tc,goingsecond)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_RULE)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end