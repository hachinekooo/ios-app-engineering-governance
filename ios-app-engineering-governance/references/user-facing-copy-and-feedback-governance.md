# User-Facing Copy And Feedback Governance

Use this reference when changing titles, labels, buttons, onboarding, empty states,
Toast, Alert, Sheet, paywalls, errors, accessibility text, or localized UI copy.

The goal is not to make every sentence sound alike. The goal is to let users quickly
understand what happened, what they can do now, and what will happen next.

## Verify The Interaction Before Writing

Do not infer an interaction from a localization key, model name, or screenshot alone.
Inspect the implementation and confirm:

- the control the user can actually see;
- the gesture the interface actually accepts;
- the state transition caused by the action;
- the boundary between complete success, partial success, and failure;
- whether the feedback is transient or must remain available for review.

Copy must name the visible control and real gesture. If content moves beneath a fixed
indicator, for example, do not instruct the user to drag an internal “playhead.”

## Use The User's Mental Model

- Prefer words users can connect to the current interface and task.
- Do not expose implementation terms such as `credential`, `policy`, `scope`, `payload`,
  internal enum cases, transport errors, or storage paths.
- Introduce a product-specific term only when the interface has explained it and the
  user needs the term to make a decision.
- Do not show raw `localizedDescription` or backend error text. Map diagnostic errors to
  stable, localized user outcomes at the presentation boundary.
- Keep diagnostic facts in privacy-safe logs; keep recovery guidance in the UI.

## Match The Surface To The Information

| Surface | Primary job | Copy budget |
| --- | --- | --- |
| Title | Identify the current place or decision | One clear noun or action |
| Button / menu | State what will happen | A verb or explicit action name |
| Toast | Confirm an immediate result or short recovery | One fact per Toast; usually at most two ordered Toasts, three only when each fact is essential |
| Alert | Ask for a consequential decision | Title states the decision, body states the consequence, buttons name the actions |
| Sheet / detail view | Explain information that needs review or multiple choices | Lead with the conclusion and current action, then layer details |
| Empty state | Explain why content is absent and how to begin | One cause or state plus one useful next action |

Do not force long explanations into a Toast by shrinking text, extending its duration, or
removing the recovery action. Move content that requires a decision or repeated reading to
an Alert, Sheet, or detail surface.

## Write Outcomes And Recovery

- For success, confirm only the result the user just completed.
- For failure, state the unfinished action and the next useful step.
- For partial success, name exactly what changed and what did not.
- Match the recovery promise to the actual error contract. A non-retryable persistent-content failure
  must not say “try again later” when the screen offers no retry and reopening cannot heal the data.
- Do not blame the user with labels such as “illegal,” “invalid,” or “wrong operation.”
- Do not use vague endings such as “Something went wrong” when retrying, reselecting,
  editing, or choosing another method is possible.
- Do not attach marketing copy to operational success or error feedback.
- When several messages are sequenced, define ordering, deduplication, cancellation, and
  collision behavior so unrelated feedback does not interleave.
- Offer contact/support only when the route is genuinely available. Prepare the destination before
  dismissing the current terminal surface so a failed handoff does not strand the user.

## Tone And Rhythm

- Clarity comes before brand voice in operational UI.
- Prefer calm, concrete language over urgency, pressure, or exaggerated reassurance.
- Keep one sentence focused on one job. Remove throat-clearing, repeated conclusions, and
  correct-sounding statements that add no information.
- A title should orient; a button should act; feedback should report; help should explain.
  Do not make one string perform all four roles.
- Poetic or emotional language belongs only where the product intentionally creates that
  experience and where it cannot obscure an action, limit, cost, or consequence.

## Localization And Accessibility

- Write each language naturally instead of translating syntax line by line.
- Use platform-standard gesture verbs such as `Tap`, `Swipe`, `Drag`, and `Touch and hold`
  only when they match the real interaction.
- Handle singular, plural, grammatical variation, numbers, dates, currency, and units with
  locale-aware APIs and localization resources.
- Chinese and English may use different line breaks or Toast segmentation, but must preserve
  the same outcome, limit, consequence, and recovery path.
- Do not reuse one string across Toast, VoiceOver, Sheet body, and marketing surfaces when
  their reading budgets or purposes differ.
- Check VoiceOver reading order and whether labels describe the control's current state and
  available action without duplicating nearby text.
- Recovery explanations and consequences must remain fully readable. Do not use truncation or a
  line limit to fit them into a fixed error container; use a scrollable detail/error surface instead.

## Engineering Boundaries

- Keep user-visible strings in the localization system, not scattered through Views or
  ViewModels as literals.
- Preserve typed domain errors and diagnostic context below the presentation boundary.
- Centralize mappings for the same user-visible outcome so entry points do not drift.
- Treat copy changes that alter a promise, entitlement, privacy boundary, destructive
  consequence, or recovery path as behavior changes, not cosmetic edits.
- When copy depends on dynamic state, test the state branches instead of snapshotting only
  the default string.

## Minimum Validation

- Verify every changed message against the real control, gesture, state transition, and
  partial-failure behavior.
- Check all supported languages on a narrow device and with larger Dynamic Type.
- Check truncation, VoiceOver order, plural branches, sequential feedback collisions, safe-area
  placement, and whether the recovery action remains reachable by scrolling.
- Mount the complete production error/feedback composition inside its real parent layout. Testing an
  isolated Text or copied Debug VStack does not prove that toolbars, overlays, or ignored safe areas
  will leave the message readable.
- Add focused tests for high-risk dynamic copy involving permissions, purchases, sharing,
  destructive actions, or access restrictions.
- If automated forbidden-term checks are useful, scope them to actual user presentation
  paths. Do not block legitimate internal identifiers, comments, or privacy-safe logs.

## Explicitly Not Accepted

- Internal implementation terms presented as user instructions.
- Raw service, framework, or localized system errors shown directly to users.
- A Toast carrying a decision, a long explanation, or more information than users can read.
- A persistent/non-retryable error described as temporary, or a support action shown without a viable route.
- Ellipsizing recovery guidance, consequences, or the only path to assistance.
- Copy written before verifying the actual interaction.
- Literal localization that changes the meaning, limit, consequence, or recovery path.
- Brand language that hides cost, privacy, entitlement, destructive behavior, or failure.
