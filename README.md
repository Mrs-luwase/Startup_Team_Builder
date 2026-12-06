<div align="center">

<img src="assets\images\banner.png" alt="Startup Team Builder" width="100%">

# Startup Team Builder

**Good ideas die at "I can't build this alone."**
A mobile app that connects people with real problems to students with the skills to solve them.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Provider](https://img.shields.io/badge/State-Provider-1B5E3A?style=for-the-badge)
![Platform](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)

[Download the APK](https://github.com/Mrs-luwase/Startup_Team_Builder/releases) · [Design on Figma](https://www.figma.com/design/2q1nVGdCAQTy2tkt3jtxqc/Startup-Team-Builder?node-id=0-1&t=NkJsBat6XSRNwWp4-1)· [Watch Demo](https://youtu.be/ztlQVF9YEdE?si=Nd4t-aiKUimh_rcB)


</div>

---

## Contents

- [The story behind it](#the-story-behind-it)
- [What the app does](#what-the-app-does)
- [Designed first, then built](#designed-first-then-built)
- [How it works under the hood](#how-it-works-under-the-hood)
- [The hardest part: filling a seat safely](#the-hardest-part-filling-a-seat-safely)
- [Who can see and change what](#who-can-see-and-change-what)
- [Run it yourself](#run-it-yourself)
- [Project structure](#project-structure)
- [What I learned](#what-i-learned)
- [What I would build next](#what-i-would-build-next)
- [Known choices](#known-choices)

---

## The story behind it

Around us, plenty of people have good ideas for solving everyday problems: a market seller who keeps stock in a notebook, a family that can't find a trustworthy plumber, a farmer who needs planting tips in Kinyarwanda. What they usually lack is the skills, and those skills are sitting in classrooms: students who can design, code, sell and research but have no real project to prove it.

**Startup Team Builder** puts both sides in one place. A person pitches an idea and lists the roles they need. Students apply with their skills and a short note. The founder picks who joins, and the team gets a board to show who does what, post progress and collect feedback from a mentor.

Success looks like this: ideas become teams, and teams become working products.

## What the app does

**For anyone with an idea (the founder)**
- Pitch an idea with the problem, the solution, a sector and a photo
- Open roles with a number of seats each, such as Developer ×2 and Designer ×1
- See every application, read the applicant's profile and certificates, then accept or reject
- Edit the idea later, or withdraw it

**For students**
- Build a profile with skills, a short bio, a portfolio link and certificates
- Browse ideas that need people, or browse people who are looking for an idea
- Apply to a role with the skills that fit and a few hours per week
- Withdraw an application while it is still pending

**For the team**
- A team board showing who holds which role, with open seats still visible
- Weekly progress updates with the hours each person gave
- Total team contribution calculated from those hours, not typed in by hand

**For mentors**
- See all teams and leave feedback that appears on the team board

**Built in from the start**
- Live data: change something on one phone, see it on another
- Loading, empty and error states, with a **Retry** button when something fails
- Friendly messages when there is no internet


## Sign up and log in

Every person has their own account, built with **Firebase Authentication** (email and password).

<div align="center">

| Welcome | Log in | Create account | 
|:---:|:---:|:---:|
| <img src="assets/screenshots/design-landing.png" width="190"> | <img src="assets/screenshots/design-login.png" width="190"> | <img src="assets/screenshots/WhatsApp Image 2026-12-01 at 12.23.49.jpeg" width="190"> 

</div>

- **Create an account** with name, email, password and a **confirm-password** check. You choose whether you will use the app as a **Builder** (pitch ideas or join a team) or a **Mentor** (give feedback).
- **Validation before anything is sent:** a valid email, a password of at least 8 characters, and both passwords matching. A show/hide eye button helps avoid typing mistakes.
- **Friendly errors** instead of technical ones: "Email or password is incorrect", "An account with this email already exists", "No internet connection".
- **A loading state** on the button while the account is created, so a double tap cannot create two accounts.
- **Stay signed in:** close the app and open it again, and you are still in. An auth gate at the top of the app decides between the welcome screen and the app. **Sign out** is in Profile → Settings.
- **A profile is saved at sign-up** in Firestore (name and role, never the email). The role cannot be changed afterwards, and this is enforced by Firestore security rules on the server, not just by hidden buttons.
- **If saving the profile fails, the new account is deleted again**, so nobody ends up with an account that has no profile.

## Designed first, then built

Before writing any code I designed every screen in Figma. It kept me honest: each screen in the app started as a screen in the design.

<div align="center">

| Welcome | Log in | Browse |
|:---:|:---:|:---:|
| <img src="assets/screenshots/design-landing.png" width="230"> | <img src="assets/screenshots/design-login.png" width="230"> | <img src="assets/screenshots/design-browse.png" width="230"> |

| Idea details | Apply for a role | Team board |
|:---:|:---:|:---:|
| <img src="assets/screenshots/design-details.png" width="230"> | <img src="assets/screenshots/design-application.png" width="230"> | <img src="assets/screenshots/design-team-board.png" width="230"> |

</div>

**And here is the running app**, captured from a real Android phone:

<div align="center">

| Apply to a role | Founder reviews applications | Edit an idea |
|:---:|:---:|:---:|
| <img src="assets/screenshots/apply.png" width="230"> | <img src="assets/screenshots/inbox.png" width="230"> | <img src="assets/screenshots/edit.png" width="230"> |

</div>

## How it works under the hood

I built this in clear layers so that each file has one job. That was the biggest idea from the state management session, and it made the project much easier to fix when something broke.

| Layer | Folder | Its one job |
|---|---|---|
| Models | `lib/models` | Describe what things are: an idea, a role, an application, a user |
| Repositories | `lib/repositories` | Talk to Firebase and nobody else does |
| State | `lib/state` | Hold the app's memory with Provider and tell screens when to redraw |
| Screens and widgets | `lib/screens`, `lib/widgets` | Only draw things and react to taps |

**Tech used**
- **Flutter and Dart** for the app
- **Firebase Authentication** for sign up and login
- **Cloud Firestore** for live cloud data and security rules
- **Provider** for state management
- **Cloudinary** (through `http` and `image_picker`) for photos

## The hardest part: filling a seat safely

Imagine one Developer seat left and the founder taps **Accept** for two applicants at almost the same moment. Without care, both get in and the team has more people than seats.

The fix is a Firestore **transaction**. In one all-or-nothing step the app:

1. reads the idea and the application as they are right now,
2. checks that the application is still `pending` and a seat is really free,
3. then fills the seat, marks the application `accepted` and adds the person to the team.

If anything changed in between, the whole step stops and the founder sees a clear message instead of a broken team.

The same care protects application states. An application moves forward from `pending` once, to `accepted`, `rejected` or `withdrawn`, and never back and forth. An accepted person can no longer "withdraw" a seat that is already counted.

## Who can see and change what

Security lives in Firestore rules, not just in hidden buttons.

- Anyone signed in can read ideas, teams and public profiles
- Phone numbers and emails live in a private area that only their owner can read
- Only the founder can edit, withdraw or delete their own idea
- Only the founder can accept or reject, and only the applicant can withdraw
- Only team members can post updates, and hours must be a whole number from 0 to 40
- Only mentors can leave feedback
- Nobody can change their account type after signing up

## Run it yourself

You need Flutter installed and an Android phone or emulator.

```bash
# 1. Get the code
git clone https://github.com/Mrs-luwase/Startup_Team_Builder.git
cd Startup_Team_Builder

# 2. Install packages
flutter pub get
```

3. **Create your own Firebase project** and add an Android app with the package name `rw.ac.auca.startup_team_builder`.
4. Download `google-services.json` and place it in `android/app/`.
5. In Firebase, switch on **Email/Password** sign-in and create a **Firestore** database, then paste in the rules from `firestore.rules`.
6. Open `lib/config.dart` and add your own Cloudinary cloud name and upload preset.
7. Run it:

```bash
flutter run
```

**Just want to try it?** Download the APK from the [Releases page](https://github.com/Mrs-luwase/Startup_Team_Builder/releases) and install it on an Android phone.

## Project structure

```
lib/
├── main.dart              # starts Firebase and the app
├── config.dart            # photo upload settings
├── models/                # Idea, Role, Application, AppUser, team items
├── repositories/          # AuthRepository, AppRepository (all Firestore work)
├── services/              # photo upload
├── state/                 # AuthState, BrowseState (Provider)
├── screens/               # login, browse, idea details, apply, inbox, team board, profile
└── widgets/               # shared pieces: cards, pills, avatars, loading and error views
```

## What I learned

I started this course as a complete beginner. Eight sessions later, this app uses almost everything we covered:

- **Dart basics** became the models and the logic that checks a seat is free
- **Widgets and layouts** became every screen, built from my Figma design
- **Navigation and forms** became pitching, applying and editing, with real validation
- **Saving data and calling APIs** taught me loading, error and retry states
- **Firebase** gave the app real accounts and live data on two phones at once
- **State management** taught me to keep screens simple and put the thinking somewhere else
- **Shipping** meant a release APK, honest documentation and a demo video

The biggest lesson was not a technique. It was that most bugs are not about code. They are about what can happen that you did not picture: two taps at once, no internet, a user who withdraws at the wrong moment. Designing for those moments is what makes an app feel real.

## What I would build next

- **Peer review hours:** members of other teams review a team, and that time counts on their own team
- **Mentor appointed by the founder** instead of every mentor seeing every team
- **Smart Match:** suggest students whose skills fit an open role
- **Kinyarwanda** language option
- **Judge scoring** for demo day
- Edit roles on a live idea, with checks so seat counts never break
- **UserNotifier for the founder and Builder.** To know updates once on their menu dashboard easily.

## Known choices

- **Withdraw works as delete.** A withdrawn idea disappears from Browse and can be re-opened. Nothing is erased, so a team's history is safe.
- **Anyone can sign up as a mentor.** That keeps the demo simple. A real launch would have an admin approve mentors.
- **Old applications keep the old idea title** after an edit.

---

<div align="center">


If this idea speaks to you, give the repo a star.

Author ~ Leiss Uwase 27064

</div>
