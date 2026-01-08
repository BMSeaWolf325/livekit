import os
import asyncio

from dotenv import load_dotenv

from livekit.agents import (
    Agent,
    AgentSession,
    JobContext,
    WorkerOptions,
    WorkerType,
    cli,
)
from livekit.plugins import openai, simli

load_dotenv(override=True)


class RoomWrapper:
    """Wrapper to make room compatible with Simli plugin expectations"""
    def __init__(self, room, identity):
        self._room = room
        self.local_participant_identity = identity
        self.name = room.name
        
    def __getattr__(self, name):
        # Forward all other attributes to the actual room
        return getattr(self._room, name)


async def entrypoint(ctx: JobContext):
    await ctx.connect()
    
    session = AgentSession(
        llm=openai.realtime.RealtimeModel(voice="alloy"),
    )

    simli_api_key = os.getenv("SIMLI_API_KEY")
    face_id = os.getenv("SIMLI_FACE_ID")

    await session.start(
        agent=Agent(instructions="You are a helpful voice AI assistant. Be conversational and friendly! Keep responses concise."),
        room=ctx.room,
    )

    room_wrapper = RoomWrapper(ctx.room, ctx.room.local_participant.identity)

    avatar = simli.AvatarSession(
        simli_config=simli.SimliConfig(
            api_key=simli_api_key,
            face_id=face_id,
        ),
    )

    await avatar.start(session, room_wrapper)
    
    print("✅ Avatar ready! Speak to start conversation.")
    
    # Keep the session alive
    try:
        while True:
            await asyncio.sleep(1)
    except asyncio.CancelledError:
        print("Session ended")


if __name__ == "__main__":
    cli.run_app(WorkerOptions(entrypoint_fnc=entrypoint, worker_type=WorkerType.ROOM))