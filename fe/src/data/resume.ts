export interface ExperienceEntry {
    role: string;
    company: string;
    start: string;
    end: string;
    bullets: string[];
}

export interface SkillGroup {
    group: string;
    items: string[];
}

export interface EducationEntry {
    degree: string;
    school: string;
    start: string;
    end: string;
}

export interface ContactLink {
    label: string;
    href: string;
    display: string;
}

export interface Resume {
    name: string;
    title: string;
    summary: string;
    experience: ExperienceEntry[];
    skills: SkillGroup[];
    education: EducationEntry[];
    contact: ContactLink[];
}

export const resume: Resume = {
    name: "Ayobami Oludemi",
    title: "Software Engineer · mobile, backend, full-stack",
    summary:
        "Full-stack engineer with 3+ years building production APIs, real-time systems and cross-platform mobile apps across fintech, logistics and e-commerce, including a fintech platform serving 100,000+ users. I'm looking for a team where I can own hard problems end to end and ship fast. I enjoy creating interesting things and challenging myself, down to writing a web server in assembly.",
    experience: [
        {
            role: "Backend Engineering Team Lead (Volunteer)",
            company: "Talent Tribe Nigeria",
            start: "Feb 2026",
            end: "present",
            bullets: [
                "Raised code quality and delivery speed for a 5-person backend squad by introducing structured PR reviews and API design standards.",
                "Cut onboarding time for new engineers with backend docs, architecture guides and knowledge-sharing sessions on API design, database patterns and distributed systems.",
                "Designed backend architecture standards with reusable service patterns, API conventions and engineering workflows shared across projects.",
            ],
        },
        {
            role: "Backend Developer",
            company: "Loadam",
            start: "Jan 2026",
            end: "Mar 2026",
            bullets: [
                "Built PostgreSQL-backed REST APIs for logistics workflows: shipment tracking, order management and real-time status updates.",
                "Improved scalability with Redis caching for frequently accessed logistics data.",
                "Smoothed frontend-backend integration by setting up API documentation and consistent endpoint contracts.",
            ],
        },
        {
            role: "Full-Stack Engineer",
            company: "Wema Bank Hackaholics",
            start: "Dec 2025",
            end: "May 2026",
            bullets: [
                "Won 2nd place co-building a KYC verification platform that improves identity verification workflows.",
                "Built secure C# backend services for identity verification, integrating external verification providers and designing APIs for automated customer onboarding.",
                "Automated deployments with GitHub Actions across GCP and Vercel, making releases consistent and cutting manual work.",
                "Reduced integration issues by defining API contracts and documentation standards between frontend and backend.",
            ],
        },
        {
            role: "Full-Stack Developer, Mobile & Backend",
            company: "Magnavisio",
            start: "May 2025",
            end: "present",
            bullets: [
                "Improved backend performance by optimizing REST API architecture, database queries and service communication in Node.js/NestJS applications.",
                "Sped up MongoDB and MySQL workloads through schema optimization, indexing and query tuning.",
                "Shipped cross-platform mobile features in Flutter/Dart with reusable components integrated with backend APIs.",
            ],
        },
        {
            role: "Head of Operations",
            company: "Dewallet",
            start: "Apr 2022",
            end: "present",
            bullets: [
                "Improved customer support operations for a fintech platform serving 100,000+ users by streamlining workflows, escalation and team coordination.",
                "Built internal tools that improved communication, reduced manual coordination and streamlined issue tracking across teams.",
                "Turned user feedback into product improvements and feature requirements, aligning engineering priorities with customer needs.",
            ],
        },
        {
            role: "Tech Support Team Lead",
            company: "Dewallet",
            start: "Jun 2020",
            end: "Apr 2022",
            bullets: [
                "Automated repetitive support workflows with Python scripts, reducing manual troubleshooting and making responses more consistent.",
                "Reduced recurring issues with structured documentation and handoff processes for the support team.",
            ],
        },
    ],
    skills: [
        {
            group: "languages",
            items: ["TypeScript", "JavaScript", "Go", "Python", "Dart", "C", "C#", "x86-64 assembly"],
        },
        { group: "mobile", items: ["Flutter", "React Native"] },
        {
            group: "backend",
            items: [
                "Node.js",
                "NestJS",
                "Gin / Echo",
                "FastAPI",
                "Flask",
                "PostgreSQL",
                "MongoDB",
                "MySQL",
                "Redis",
                "Firebase",
                "Supabase",
                "Linux",
            ],
        },
        {
            group: "tools",
            items: ["Git", "Docker", "GitHub Actions", "GCP", "Vercel", "Render", "NGINX", "Next.js", "Astro"],
        },
    ],
    education: [
        {
            degree: "B.Tech, Quantity Surveying (Dean's List 2021, 2022)",
            school: "Federal University of Technology Akure",
            start: "Oct 2018",
            end: "Oct 2024",
        },
        {
            degree: "Software Engineering Programme, Backend Specialization",
            school: "ALX",
            start: "May 2023",
            end: "Jul 2024",
        },
        {
            degree: "Founder Academy, Entrepreneurship & Tech Startup Leadership",
            school: "ALX",
            start: "Sep 2023",
            end: "Nov 2024",
        },
    ],
    contact: [
        {
            label: "github",
            href: "https://github.com/Ayobami0",
            display: "github",
        },
        {
            label: "email",
            href: "mailto:oludemiayobami@gmail.com",
            display: "oludemiayobami@gmail.com",
        },
        {
            label: "linkedin",
            href: "https://www.linkedin.com/in/ayobami-oludemi-997323225",
            display: "linkedin",
        },
    ],
};
