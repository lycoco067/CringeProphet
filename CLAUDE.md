# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**흑역사 예언자 (Cringe Prophet / Dark History Prophet)** - A viral web app where users upload past photos and their age, and AI humorously predicts embarrassing moments from that era. Target audience: Gen Z and millennials who enjoy self-deprecating humor and SNS sharing.

## Tech Stack

- **Ruby**: 3.3.10
- **Rails**: 8.1.1
- **Database**: SQLite3
- **Frontend**: Hotwire (Turbo + Stimulus), Tailwind CSS, Importmap
- **Asset Pipeline**: Propshaft
- **Background Jobs**: Solid Queue
- **Caching**: Solid Cache
- **WebSockets**: Solid Cable
- **Deployment**: Kamal (Docker-based)

## Common Commands

```bash
# Setup & Run
bin/setup              # Install deps, prepare DB, start server
bin/setup --skip-server  # Setup without starting server
bin/dev                # Start development server

# Testing
bin/rails test         # Run unit/integration tests
bin/rails test:system  # Run system tests (Capybara + Selenium)
bin/rails test test/models/user_test.rb  # Single test file
bin/rails test test/models/user_test.rb:42  # Specific test line

# Code Quality
bin/rubocop            # Ruby linting (rails-omakase style)
bin/rubocop -a         # Auto-fix lint issues
bin/brakeman           # Security vulnerability scan
bin/bundler-audit      # Gem security audit
bin/importmap audit    # JS dependency audit

# Full CI Suite
bin/ci                 # Runs all checks: setup, lint, security, tests
```

## Architecture Notes

- Standard Rails 8 structure with Hotwire for reactive UI
- Database files stored in `storage/` directory
- Production uses separate SQLite databases for cache, queue, and cable
- PRD and component specs in `claudedocs/000_/`

## Core Flow (from PRD)

```
[Photo Upload] → [Age Input] → [AI Analysis] → [Cringe Prediction] → [Result Card] → [Share]
```

Output format: Instagram Story optimized cards (1080x1920) with watermark.

##General Development Rules
메일 발송은 resend를 사용해줘
exception_notification gem을 사용해 오류 메일을 to.flyingmate@gmail.com로 발송해줘
데이터베이스는 sqlite3를 사용해
어드민은 gem 사용 없이 직접 구축해줘
devise로 로그인 & 회원가입을 구현해주고 shadcn 스타일로 만들어줘
enum 문법은 최신 레일즈 8기준으로 해줘 (예: enum :status, { pending: 0, processing: 1 })
사용자 ux 몰입을 고려해 간단하게 만들어
JS는 Stimulus 구조로 관리, CSS는 Tailwind로 구현
자주 사용할 만한 것들은 파샬로 분리해서 구현해
기존 디자인은 절대로 마음대로 바꾸지마. 내가 콕집어서 명령했을때만 바꿔
서버실행할땐 ./bin/dev로 7000포트에서 해
tabler 아이콘을 cdn을 통해 적용해줘 
