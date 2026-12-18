class ThrowableBoulder : ScriptActor
{
	ThrowableBoulder(kActor @actor)
    {
		super(@actor);
	}
	
	//----------------------------------
	// Enemies that disappear on death will cause a crash if it is
	// killed while picking up this actor.
	// Instead, we will despawn the boulder when one of them touches it.
	void OnCollide(kActor@ pCollider)
	{
		if (pCollider is null)
		{
			return;
		}
		
		switch (pCollider.Type())
		{
			case kActor_AI_Compy:
			case kActor_AI_SpiderHatchling:
			case kActor_AI_Deadman:
			case kActor_AI_SwampWasp:
			case kActor_AI_Grub:
			case kActor_AI_FleshWorm:
				self.Remove();
		}
	}
}