---
layout: page
permalink: /team/
title: team
description: Current & former students, postdocs, and trainees
nav: true
nav_order: 2
---

<style>
  .team-grid {
    --card-w: 170px;     /* tile width: was about 200px, so this is about 15% smaller */
    --name-size: .9rem;   /* name font size: try .9rem or 1.1rem */
    --text-size: .8rem;  /* role, topic and "Now:" font size */
    display: grid;
    grid-template-columns: repeat(auto-fill, var(--card-w));
    gap: 1.25rem;
    justify-content: start;
    margin-bottom: 1.5rem;
  }
  .team-card { border: 1px solid var(--global-divider-color, #ddd); border-radius: 6px; overflow: hidden; background: var(--global-card-bg-color, transparent); }
  .team-card img { width: 100%; aspect-ratio: 1 / 1; object-fit: cover; display: block; }
  .team-body { padding: .6rem .7rem; }
  .team-name { font-size: var(--name-size); font-weight: 600; margin: 0 0 .1rem; }
  .team-role { font-size: var(--text-size); opacity: .75; margin: 0 0 .4rem; }
  .team-topic { font-size: var(--text-size); margin: 0 0 .3rem; }
  .team-now { font-size: var(--text-size); opacity: .75; margin: 0; }
</style>

{% assign groups = "current|former" | split: "|" %}
{% for g in groups %}
  {% assign people = site.data.team[g] %}
  {% if people and people.size > 0 %}
<h2 class="mt-4 mb-3">{{ g | capitalize }}</h2>
<div class="team-grid">
    {% for p in people %}
  <div class="team-card">
    {% if p.image %}<img src="{{ '/assets/img/team/' | append: p.image | relative_url }}" alt="{{ p.name }}" loading="lazy">{% endif %}
    <div class="team-body">
      <div class="team-name">{% if p.url %}<a href="{{ p.url }}">{{ p.name }}</a>{% else %}{{ p.name }}{% endif %}</div>
      {% if p.role %}<p class="team-role">{{ p.role }}</p>{% endif %}
      {% if p.topic %}<p class="team-topic"><em>{{ p.topic }}</em></p>{% endif %}
      {% if p.now %}<p class="team-now">Now: {{ p.now }}</p>{% endif %}
      </div>
    </div>
  </div>
    {% endfor %}
</div>
  {% endif %}
{% endfor %}
