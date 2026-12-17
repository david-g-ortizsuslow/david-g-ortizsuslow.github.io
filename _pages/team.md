---
layout: page
permalink: /team/
title: Team
description: Current and former students, postdocs, and collaborators
nav: true
nav_order: 2
---

<style>
  .team-card img { width: 100%; aspect-ratio: 1 / 1; object-fit: cover; }
  .team-card .card-title { margin-bottom: .1rem; }
  .team-card .team-role { font-size: .9rem; opacity: .75; margin-bottom: .5rem; }
  .team-card .team-topic { font-size: .9rem; margin-bottom: .4rem; }
  .team-card .team-now { font-size: .85rem; opacity: .75; margin-bottom: 0; }
</style>

{% assign groups = "current|former" | split: "|" %}
{% for g in groups %}
  {% assign people = site.data.team[g] %}
  {% if people and people.size > 0 %}
<h2 class="mt-4 mb-3">{{ g | capitalize }}</h2>
<div class="row">
    {% for p in people %}
  <div class="col-6 col-md-4 col-lg-3 mb-4">
    <div class="card team-card h-100">
      {% if p.image %}<img src="{{ '/assets/img/team/' | append: p.image | relative_url }}" alt="{{ p.name }}" loading="lazy">{% endif %}
      <div class="card-body">
        <h5 class="card-title">{% if p.url %}<a href="{{ p.url }}">{{ p.name }}</a>{% else %}{{ p.name }}{% endif %}</h5>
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
