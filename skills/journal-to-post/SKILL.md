---
name: journal-to-post
description: Convert personal journal entries into shareable social media posts
version: 1.0.0
author: theflohart
tags: [content, writing, social-media, journaling]
---

# Journal to Post

Convert personal reflections, journal entries, or voice notes into shareable content — whether social posts, internal updates, or newsletters.

## Usage

```
/journal-to-post [journal text or file path] [--format social|3p-update|newsletter]
```

## How It Works

1. **Input:** Provide journal text directly or a file path
2. **Process:** Extract universal insights from personal experience and format appropriately
3. **Output:** 1-3 polished pieces ready to share/post

## Output Formats

### Social Post (X, LinkedIn, Mastodon)
- Punchy, direct voice
- Hook that challenges assumptions
- Specific details (numbers, timeframes)
- 280 chars (X) or thread-able

### 3P Update (Progress/Plans/Problems)
- Structured for internal teams
- Clear progress bullets
- Upcoming plans/goals
- Honest problems/blockers

### Newsletter Snippet
- Story-first approach
- Broader insights for larger audience
- Less personal, more universally relevant
- 1-3 paragraphs

## Voice Guidelines

### Do

- Direct, confident, no hedging
- First person when sharing experience
- Punchy hooks that challenge assumptions
- Specific details that add credibility (numbers, timeframes)
- Match format to audience (casual for social, professional for 3P)

### Don't

- Include too personal/private details
- Write vague platitudes
- Use "I learned that..." framing (show, don't tell)
- Sound like typical self-help content
- Include internal/confidential information in social posts

## What Gets Extracted

- Universal insights from personal experience
- Counterintuitive observations
- Patterns you've noticed
- Specific data points that anchor the insight
- Problems solved or lessons earned through doing

## Transformation Examples (Social Posts)

### Example 1

**Journal:**
> "Noticed my energy dropped after that difficult meeting. Took 3 hours of walking before I felt normal again."

**Post:**
> "Your body keeps score of difficult conversations. My energy tanked after one meeting yesterday. Took 3 hours of walking to recover. Most people ignore this and wonder why they're exhausted by Friday."

---

### Example 2

**Journal:**
> "Had a breakthrough in meditation today - realized I've been trying to 'achieve' stillness instead of just noticing what's already there."

**Post:**
> "The meditation trap: trying to achieve stillness. The shift: noticing stillness is already there, underneath the noise. Took me 2 years to stop efforting."

---

### Example 3

**Journal:**
> "Spent 4 hours debugging something that turned out to be a typo. Frustrated but also funny in hindsight."

**Post:**
> "4 hours debugging. The fix? A typo. One character. This is the job. The gap between 'stuck' and 'solved' is often embarrassingly small."

---

## Transformation Examples (3P Update)

### Journal Entry

**Journal:**
> "This week was a sprint. Got the new auth system shipped, but the performance was worse than expected. Turns out the legacy service isn't optimized for concurrent requests. Team's planning a refactor next sprint, but we needed to get something out the door. Good news: users are happy with the new UX. Bad news: we're investigating the slow response times now."

**3P Update:**
> **Progress**
> - Shipped new auth system with improved UX
> - Integrated with 3 partner services
> - 95% login completion rate (up from 87%)
>
> **Plans**
> - Q1: Optimize legacy service for concurrent requests
> - Negotiate SLA with partners on API reliability
> - Add monitoring dashboard for response times
>
> **Problems**
> - New auth system has higher latency than expected (investigating)
> - Legacy service not built for this traffic pattern (needs refactor)
> - One partner API is unstable (working on fallback)

---

## Transformation Examples (Newsletter)

### Journal Entry

**Journal:**
> "Been thinking about how remote work changes communication. We have this Slack where people just dump things. No one reads the long posts. Started tagging important messages with emoji, and suddenly people found them. Small change, big difference."

**Newsletter Snippet:**
> **How emoji changed our remote communication**
>
> Remote teams struggle with information overload. Our Slack is often a firehose — long-form posts disappear between notifications and quick threads.
>
> We started tagging important updates with a single emoji (📌 for decisions, ⚠️ for blockers, ✅ for wins). The effect was immediate. People searched for emoji before scrolling through walls of text.
>
> It's a tiny pattern, but it reveals something larger: remote communication tools optimize for volume, not for importance. The fix isn't better tools — it's better protocols on existing tools.

## Output

For each generated post:

1. **Show the post** - Ready to copy/paste
2. **Explain the transformation** - What was extracted, what was removed
3. **Offer variations** - Different angles or platforms (X vs LinkedIn)

## Tips for Better Results

- Include specific numbers and timeframes in your journal
- Note your emotional state, not just events
- Capture the "aha moment" or shift in thinking
- Don't self-censor in the journal - the skill will filter for you

## Delegation
This skill's work MUST be delegated to a sub-agent (Codex, Gemini, or Grok). The main session dispatches only.
