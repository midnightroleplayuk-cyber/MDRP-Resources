(() => {
    const app = document.getElementById('app');
    const device = document.querySelector('.device');
    const departmentNav = document.getElementById('departments');
    const departmentName = document.getElementById('department-name');
    const formTitle = document.getElementById('form-title');
    const formDescription = document.getElementById('form-description');
    const formFields = document.getElementById('form-fields');
    const complaintForm = document.getElementById('complaint-form');
    const complaintProgress = document.getElementById('complaint-progress');
    const departmentImage = document.getElementById('department-image');
    const departmentImageFallback = document.getElementById('department-image-fallback');
    const confirmation = document.getElementById('submission-confirmation');
    const confirmationDepartment = document.getElementById('confirmation-department');
    const confirmationReference = document.getElementById('confirmation-reference');
    const complaintsList = document.getElementById('complaints');
    const complaintCount = document.getElementById('complaint-count');
    const reviewEmpty = document.getElementById('review-empty');
    const reviewRecord = document.getElementById('review-record');
    const reviewRecordTitle = document.getElementById('review-record-title');
    const reviewRecordDate = document.getElementById('review-record-date');
    const reviewFields = document.getElementById('review-fields');
    const workflowStatus = document.getElementById('workflow-status');
    const workflowAssignee = document.getElementById('workflow-assignee');
    const deleteComplaintButton = document.getElementById('delete-complaint');
    const deleteConfirmation = document.getElementById('delete-confirmation');
    const deleteConfirmationReference = document.getElementById('delete-confirmation-reference');
    const cancelDeleteComplaintButton = document.getElementById('cancel-delete-complaint');
    const confirmDeleteComplaintButton = document.getElementById('confirm-delete-complaint');
    const internalNoteList = document.getElementById('internal-note-list');
    const internalNote = document.getElementById('internal-note');
    const toast = document.getElementById('toast');
    const closeButton = document.getElementById('close');
    const workspaceTabs = [...document.querySelectorAll('.workspace-tab')];
    const workspaceViews = {
        submit: document.getElementById('submit-view'),
        review: document.getElementById('review-view'),
    };

    const sectionInfo = {
        incident: {
            title: 'Incident details',
            guidance: 'Tell us when and where this happened. Add any identifying details you know.',
        },
        details: {
            title: 'What happened?',
            guidance: 'Describe the events in your own words. Include only details relevant to your complaint.',
        },
        outcome: {
            title: 'What would help?',
            guidance: 'Tell us what outcome or response you are hoping for. This section may be optional.',
        },
    };
    const sectionOrder = ['incident', 'details', 'outcome'];
    const supportedTabletStyles = ['rugged'];
    const statusLabels = {
        received: 'Received',
        in_review: 'In review',
        resolved: 'Resolved',
        closed: 'Closed',
    };
    const previewMode = new URLSearchParams(window.location.search).has('preview');
    const previewRole = new URLSearchParams(window.location.search).get('role') || 'complainant';

    let bootstrap = null;
    let activeDepartment = null;
    let activeTab = 'submit';
    let complaints = [];
    let assignees = [];
    let selectedComplaint = null;
    let formSections = [];
    let currentSectionIndex = 0;
    let toastTimer = null;
    let departmentImageRequest = 0;
    let complaintsRequestId = 0;
    let complaintDetailRequestId = 0;
    let resolveDeleteConfirmation = null;
    let deleteConfirmationReturnFocus = null;
    const previewRecords = {};
    const previewReferences = {};
    const deletedPreviewRecords = {};

    function fetchNui(endpoint, payload = {}) {
        if (previewMode) {
            if (endpoint === 'list') {
                return Promise.resolve({
                    ok: true,
                    complaints: deletedPreviewRecords[payload.department] ? [] : [getPreviewRecord(payload.department)],
                    assignees: [{ serverId: 1, name: 'Taylor Staff' }],
                });
            }
            if (endpoint === 'getComplaintDetail') {
                if (deletedPreviewRecords[payload.department]) {
                    return Promise.resolve({ ok: false, error: 'This complaint is no longer available.' });
                }
                return Promise.resolve({ ok: true, complaint: getPreviewRecord(payload.department) });
            }
            if (endpoint === 'deleteComplaint') {
                deletedPreviewRecords[payload.department] = true;
                return Promise.resolve({ ok: true });
            }
            if (endpoint === 'updateWorkflow') {
                const record = getPreviewRecord(payload.department);
                record.status = payload.status;
                record.assignedName = payload.assignee === 'clear' ? null : 'Taylor Staff';
                return Promise.resolve({ ok: true });
            }
            if (endpoint === 'addInternalNote') {
                const record = getPreviewRecord(payload.department);
                record.notes.push({ author: 'Taylor Staff', note: payload.note, createdAt: 'Just now' });
                return Promise.resolve({ ok: true, id: record.notes.length });
            }
            if (endpoint === 'submit') {
                const department = payload.department;
                previewReferences[department] = (previewReferences[department] || 0) + 1;
                return Promise.resolve({
                    ok: true,
                    id: `PREVIEW-${department}-${previewReferences[department]}`,
                    reference: previewReferences[department],
                });
            }
            return Promise.resolve({ ok: true });
        }

        return fetch(`https://${GetParentResourceName()}/${endpoint}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(payload),
        })
            .then((response) => response.json())
            .catch(() => ({ ok: false, error: 'Unable to reach the complaints resource.' }));
    }

    function getPreviewRecord(departmentId) {
        if (!previewRecords[departmentId]) {
            const titles = {
                police: 'Police complaint',
                ambulance: 'Ambulance complaint',
                fire: 'Fire service complaint',
            };
            const contactLabels = {
                police: 'officer_details',
                ambulance: 'crew_details',
                fire: 'crew_details',
            };
            previewRecords[departmentId] = {
                id: `${departmentId === 'police' ? 'P' : departmentId === 'ambulance' ? 'A' : 'F'}-1042`,
                reference: 1,
                submitter: 'Alex Morgan',
                status: 'received',
                assignedName: null,
                createdAt: 'Today, 14:32',
                data: {
                    incident_date: '2026-11-18',
                    location: 'Market Street, central area',
                    [contactLabels[departmentId]]: 'Unit 12',
                    complaint: `Preview ${titles[departmentId] || 'record'} details for staff review.`,
                    outcome: 'A clear response and explanation.',
                },
                notes: [],
            };
        }
        return previewRecords[departmentId];
    }

    function showToast(message, isError = false) {
        toast.textContent = message;
        toast.classList.toggle('is-error', isError);
        toast.classList.add('is-visible');
        window.clearTimeout(toastTimer);
        toastTimer = window.setTimeout(() => toast.classList.remove('is-visible'), 3200);
    }

    function requestDeleteConfirmation(reference) {
        if (resolveDeleteConfirmation) return Promise.resolve(false);

        deleteConfirmationReference.textContent = String(reference);
        deleteConfirmationReturnFocus = document.activeElement;
        deleteConfirmation.classList.remove('is-hidden');

        return new Promise((resolve) => {
            resolveDeleteConfirmation = resolve;
            cancelDeleteComplaintButton.focus();
        });
    }

    function closeDeleteConfirmation(confirmed) {
        if (!resolveDeleteConfirmation) return;

        const resolve = resolveDeleteConfirmation;
        resolveDeleteConfirmation = null;
        deleteConfirmation.classList.add('is-hidden');
        resolve(confirmed);

        if (!confirmed && deleteConfirmationReturnFocus?.isConnected) {
            deleteConfirmationReturnFocus.focus();
        }
        deleteConfirmationReturnFocus = null;
    }

    function escapeId(value) {
        return String(value).replace(/[^a-zA-Z0-9_-]/g, '_');
    }

    function getAllowedTabletStyles() {
        const configured = bootstrap?.tabletStyles;
        if (!Array.isArray(configured)) return supportedTabletStyles;
        return supportedTabletStyles.filter((style) => configured.includes(style));
    }

    function applyConfiguredTabletStyle() {
        const allowed = getAllowedTabletStyles();
        const style = allowed.includes(activeDepartment?.tabletStyle)
            ? activeDepartment.tabletStyle
            : allowed.includes(bootstrap?.defaultStyle)
                ? bootstrap.defaultStyle
                : allowed[0];
        if (!style) {
            device.removeAttribute('data-style');
            return false;
        }
        device.dataset.style = style;
        return true;
    }

    function getDepartmentImageUrl(value) {
        if (typeof value !== 'string' || !value || value.length > 240) return null;

        let path;
        try {
            path = decodeURIComponent(value).replace(/\\/g, '/').replace(/^(?:\.\/)+/, '');
        } catch {
            return null;
        }

        if (/^[a-z][a-z0-9+.-]*:/i.test(path) || path.startsWith('/') || path.includes('?') || path.includes('#')) {
            return null;
        }
        if (path.startsWith('web/')) path = path.slice(4);
        if (path.split('/').some((segment) => !segment || segment === '.' || segment === '..')) return null;

        return new URL(path, window.location.href).href;
    }

    function showDepartmentImage(department) {
        const request = ++departmentImageRequest;
        departmentImage.classList.add('is-hidden');
        departmentImage.removeAttribute('src');
        departmentImage.onload = null;
        departmentImage.onerror = null;
        departmentImageFallback.classList.remove('is-hidden');

        const imageUrl = getDepartmentImageUrl(department.image);
        if (!imageUrl) return;

        departmentImage.onload = () => {
            if (request !== departmentImageRequest) return;
            departmentImage.classList.remove('is-hidden');
            departmentImageFallback.classList.add('is-hidden');
        };
        departmentImage.onerror = () => {
            if (request !== departmentImageRequest) return;
            departmentImage.classList.add('is-hidden');
            departmentImageFallback.classList.remove('is-hidden');
            departmentImage.removeAttribute('src');
        };
        departmentImage.src = imageUrl;
    }

    function makeIcon(department) {
        const icon = document.createElement('span');
        icon.className = 'nav-icon';
        icon.setAttribute('aria-hidden', 'true');
        const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        svg.setAttribute('viewBox', '0 0 24 24');
        const path = document.createElementNS('http://www.w3.org/2000/svg', 'path');
        const iconPaths = {
            police: 'M12 3 4.5 6v5.3c0 4.4 3.2 8.5 7.5 9.7 4.3-1.2 7.5-5.3 7.5-9.7V6L12 3Z',
            ambulance: 'M3 7h11v10H3zM14 10h4l3 3v4h-7zM7 17a2 2 0 1 0 0 .1M17 17a2 2 0 1 0 0 .1M8 10v4m-2-2h4',
            fire: 'M12 3c1.6 3.1.4 4.8-.8 6.1C9.4 7.8 9 6.2 9.4 5 5.7 8.1 4 11 4 14.2a8 8 0 0 0 16 0c0-3.5-2.2-6.7-5.4-9.3.2 2.4-.5 3.5-1.8 4.4C13.6 7.3 13.4 5 12 3Z',
        };
        path.setAttribute('d', iconPaths[department.id] || iconPaths.police);
        svg.append(path);
        icon.append(svg);
        return icon;
    }

    function renderDepartments() {
        departmentNav.replaceChildren();
        bootstrap.departments.forEach((department) => {
            const button = document.createElement('button');
            button.type = 'button';
            button.className = 'department-button';
            button.classList.toggle('is-active', department.id === activeDepartment.id);
            button.setAttribute('aria-current', department.id === activeDepartment.id ? 'page' : 'false');
            button.append(makeIcon(department));
            const label = document.createElement('span');
            label.textContent = department.label;
            button.append(label);
            button.addEventListener('click', () => selectDepartment(department.id));
            departmentNav.append(button);
        });
    }

    function createField(field) {
        const wrapper = document.createElement('div');
        wrapper.className = 'field';
        if (field.type === 'textarea' || field.type === 'select') wrapper.classList.add('is-wide');

        const id = `field-${escapeId(field.name)}`;
        const label = document.createElement('label');
        label.htmlFor = id;
        label.append(document.createTextNode(field.label));
        if (field.required) {
            const required = document.createElement('span');
            required.className = 'required-marker';
            required.textContent = ' *';
            label.append(required);
        } else {
            const optional = document.createElement('span');
            optional.className = 'optional-marker';
            optional.textContent = ' (optional)';
            label.append(optional);
        }

        let control;
        if (field.type === 'textarea') {
            control = document.createElement('textarea');
            control.rows = 4;
            control.placeholder = 'Add the relevant details';
        } else if (field.type === 'select') {
            control = document.createElement('select');
            const placeholder = document.createElement('option');
            placeholder.value = '';
            placeholder.textContent = 'Choose an option';
            control.append(placeholder);
            (field.options || []).forEach((option) => {
                const item = document.createElement('option');
                item.value = typeof option === 'object' ? String(option.value) : String(option);
                item.textContent = typeof option === 'object' ? String(option.label || option.value) : String(option);
                control.append(item);
            });
        } else {
            control = document.createElement('input');
            control.type = ['text', 'date', 'number'].includes(field.type) ? field.type : 'text';
            if (field.type === 'text') control.placeholder = 'Enter details';
            if (field.type === 'number') control.step = 'any';
        }

        control.id = id;
        control.name = field.name;
        control.required = Boolean(field.required);
        if (field.maxLength && control.maxLength !== undefined && field.type !== 'number' && field.type !== 'date') {
            control.maxLength = field.maxLength;
        }
        label.append(control);
        wrapper.append(label);

        if (field.hint) {
            const hint = document.createElement('span');
            hint.className = 'field-hint';
            hint.textContent = field.hint;
            wrapper.append(hint);
        }
        return wrapper;
    }

    function renderProgress() {
        complaintProgress.replaceChildren();
        const summary = document.createElement('div');
        summary.className = 'progress-summary';
        const copy = document.createElement('div');
        const number = document.createElement('span');
        number.id = 'progress-step-number';
        number.className = 'eyebrow';
        const title = document.createElement('strong');
        title.id = 'progress-step-title';
        const description = document.createElement('p');
        description.id = 'progress-step-description';
        copy.append(number, title, description);
        const percentage = document.createElement('span');
        percentage.id = 'progress-percentage';
        percentage.className = 'progress-percentage';
        summary.append(copy, percentage);

        const steps = document.createElement('ol');
        steps.id = 'progress-steps';
        steps.className = 'progress-steps';
        formSections.forEach((section) => {
            const item = document.createElement('li');
            item.dataset.section = section.id;
            item.textContent = sectionInfo[section.id].title;
            steps.append(item);
        });

        const track = document.createElement('div');
        track.className = 'progress-track';
        const fill = document.createElement('span');
        fill.id = 'progress-fill';
        track.append(fill);
        complaintProgress.append(summary, steps, track);
    }

    function setCurrentSection(index) {
        if (!formSections.length) return;
        currentSectionIndex = Math.max(0, Math.min(index, formSections.length - 1));
        formSections.forEach((section, sectionIndex) => {
            section.element.classList.toggle('is-hidden', sectionIndex !== currentSectionIndex);
            const step = document.querySelector(`#progress-steps [data-section="${section.id}"]`);
            step.classList.toggle('is-complete', sectionIndex < currentSectionIndex);
            step.classList.toggle('is-current', sectionIndex === currentSectionIndex);
            if (sectionIndex === currentSectionIndex) {
                step.setAttribute('aria-current', 'step');
            } else {
                step.removeAttribute('aria-current');
            }
        });

        const section = formSections[currentSectionIndex];
        const info = sectionInfo[section.id];
        document.getElementById('progress-step-number').textContent = `STEP ${currentSectionIndex + 1} OF ${formSections.length}`;
        document.getElementById('progress-step-title').textContent = info.title;
        document.getElementById('progress-step-description').textContent = info.guidance;
        const percentage = Math.round(((currentSectionIndex + 1) / formSections.length) * 100);
        document.getElementById('progress-percentage').textContent = `${percentage}%`;
        document.getElementById('progress-fill').style.width = `${percentage}%`;
        document.getElementById('step-back').classList.toggle('is-hidden', currentSectionIndex === 0);
        document.getElementById('step-next').classList.toggle('is-hidden', currentSectionIndex === formSections.length - 1);
        document.getElementById('submit-complaint').classList.toggle('is-hidden', currentSectionIndex !== formSections.length - 1);
    }

    function renderForm() {
        formTitle.textContent = activeDepartment.form.title || activeDepartment.label;
        formDescription.textContent = activeDepartment.form.description || '';
        formFields.replaceChildren();
        formSections = [];

        const availableSections = new Set((activeDepartment.form.fields || []).map((field) => sectionInfo[field.section] ? field.section : 'details'));
        const orderedSections = sectionOrder.filter((section) => availableSections.has(section));
        orderedSections.forEach((sectionId) => {
            const sectionElement = document.createElement('section');
            sectionElement.className = 'field-section';
            sectionElement.dataset.section = sectionId;
            const heading = document.createElement('div');
            heading.className = 'field-section-heading';
            const title = document.createElement('h3');
            title.textContent = sectionInfo[sectionId].title;
            const description = document.createElement('p');
            description.textContent = sectionInfo[sectionId].guidance;
            heading.append(title, description);
            const fields = document.createElement('div');
            fields.className = 'form-fields';
            (activeDepartment.form.fields || [])
                .filter((field) => (sectionInfo[field.section] ? field.section : 'details') === sectionId)
                .forEach((field) => fields.append(createField(field)));
            sectionElement.append(heading, fields);
            formFields.append(sectionElement);
            formSections.push({ id: sectionId, element: sectionElement });
        });

        complaintForm.reset();
        complaintForm.classList.remove('is-hidden');
        confirmation.classList.add('is-hidden');
        renderProgress();
        setCurrentSection(0);
    }

    function validateSection(sectionIndex) {
        const section = formSections[sectionIndex];
        const invalid = [...section.element.querySelectorAll('input, textarea, select')]
            .find((control) => !control.checkValidity());
        if (!invalid) return true;
        invalid.reportValidity();
        invalid.focus();
        return false;
    }

    function findInvalidSection() {
        return formSections.findIndex((section) => [...section.element.querySelectorAll('input, textarea, select')]
            .some((control) => !control.checkValidity()));
    }

    function renderWorkspaceTabs() {
        const allowed = {
            submit: true,
            review: Boolean(activeDepartment.canReview),
        };
        workspaceTabs.forEach((tab) => {
            const key = tab.dataset.tab;
            if (key !== 'submit') tab.classList.toggle('is-hidden', !allowed[key]);
            tab.classList.toggle('is-active', key === activeTab);
            tab.setAttribute('aria-selected', key === activeTab ? 'true' : 'false');
        });
        Object.entries(workspaceViews).forEach(([key, view]) => {
            view.classList.toggle('is-hidden', key !== activeTab);
        });
    }

    async function selectTab(tab) {
        if (tab === 'review' && !activeDepartment.canReview) return;
        activeTab = tab;
        renderWorkspaceTabs();
        if (tab === 'review') await loadComplaints();
    }

    async function selectDepartment(departmentId) {
        const department = bootstrap.departments.find((entry) => entry.id === departmentId);
        if (!department) return;
        complaintsRequestId += 1;
        complaintDetailRequestId += 1;
        activeDepartment = department;
        selectedComplaint = null;
        complaints = [];
        assignees = [];
        reviewRecord.classList.add('is-hidden');
        reviewEmpty.classList.remove('is-hidden');
        reviewFields.replaceChildren();
        internalNoteList.replaceChildren();
        app.dataset.department = department.id;
        showDepartmentImage(department);
        renderDepartments();
        departmentName.textContent = department.label;
        renderForm();
        applyConfiguredTabletStyle();
        const nextTab = activeTab === 'review' && !department.canReview ? 'submit' : activeTab;
        await selectTab(nextTab);
    }

    function renderComplaintList() {
        complaintsList.replaceChildren();
        complaintCount.textContent = String(complaints.length);

        if (!complaints.length) {
            const empty = document.createElement('div');
            empty.className = 'empty-state';
            empty.textContent = 'No recent complaints for this department.';
            complaintsList.append(empty);
            return;
        }

        complaints.forEach((complaint, index) => {
            const button = document.createElement('button');
            button.type = 'button';
            button.className = 'complaint-row';
            button.classList.toggle('is-selected', String(complaint.id) === String(selectedComplaint?.id));
            const marker = document.createElement('span');
            marker.className = 'record-marker';
            marker.textContent = String(complaint.reference || index + 1).padStart(2, '0');
            const copy = document.createElement('span');
            copy.className = 'record-copy';
            const title = document.createElement('strong');
            title.textContent = complaint.submitter || `Complaint #${complaint.id}`;
            const subtitle = document.createElement('span');
            subtitle.textContent = complaint.assignedName
                ? `${complaint.createdAt || 'Recently submitted'} · assigned to ${complaint.assignedName}`
                : complaint.createdAt || 'Recently submitted';
            copy.append(title, subtitle);
            const status = document.createElement('span');
            status.className = `status-pill status-${escapeId(complaint.status || 'received')}`;
            status.textContent = statusLabels[complaint.status] || 'Received';
            button.append(marker, copy, status);
            button.addEventListener('click', () => loadComplaintDetail(complaint.id));
            complaintsList.append(button);
        });
    }

    async function loadComplaints() {
        if (!activeDepartment.canReview) {
            complaints = [];
            renderComplaintList();
            return;
        }
        const departmentId = activeDepartment.id;
        const requestId = ++complaintsRequestId;

        complaintsList.replaceChildren();
        const loading = document.createElement('div');
        loading.className = 'empty-state';
        loading.textContent = 'Loading department records…';
        complaintsList.append(loading);

        const result = await fetchNui('list', { department: departmentId });
        if (requestId !== complaintsRequestId || activeDepartment?.id !== departmentId) return;
        if (!result?.ok) {
            complaints = [];
            renderComplaintList();
            showToast(result?.error || 'Could not load complaints.', true);
            return;
        }
        complaints = result.complaints || [];
        assignees = result.assignees || [];
        renderComplaintList();
    }

    function renderComplaintDetail(complaint) {
        selectedComplaint = complaint;
        reviewEmpty.classList.add('is-hidden');
        reviewRecord.classList.remove('is-hidden');
        reviewRecordTitle.textContent = `Complaint ${complaint.reference || complaint.id}`;
        reviewRecordDate.textContent = complaint.createdAt || '';
        workflowStatus.value = statusLabels[complaint.status] ? complaint.status : 'received';
        deleteComplaintButton.classList.toggle('is-hidden', complaint.status !== 'resolved');

        workflowAssignee.replaceChildren();
        const keep = document.createElement('option');
        keep.value = 'keep';
        keep.textContent = complaint.assignedName ? `Keep assignment: ${complaint.assignedName}` : 'Keep current assignment';
        workflowAssignee.append(keep);
        const clear = document.createElement('option');
        clear.value = 'clear';
        clear.textContent = 'Unassigned';
        workflowAssignee.append(clear);
        assignees.forEach((assignee) => {
            const option = document.createElement('option');
            option.value = String(assignee.serverId);
            option.textContent = assignee.name;
            workflowAssignee.append(option);
        });
        workflowAssignee.value = complaint.assignedName ? 'keep' : 'clear';

        reviewFields.replaceChildren();
        const fieldsByName = new Map((activeDepartment.form.fields || []).map((field) => [field.name, field.label]));
        Object.entries(complaint.data || {}).forEach(([name, value]) => {
            const row = document.createElement('div');
            row.className = 'detail-field';
            const label = document.createElement('strong');
            label.textContent = fieldsByName.get(name) || name;
            const content = document.createElement('span');
            content.textContent = String(value);
            row.append(label, content);
            reviewFields.append(row);
        });

        internalNoteList.replaceChildren();
        const notes = complaint.notes || [];
        if (!notes.length) {
            const empty = document.createElement('p');
            empty.className = 'note-empty';
            empty.textContent = 'No internal notes yet.';
            internalNoteList.append(empty);
        } else {
            notes.forEach((note) => {
                const entry = document.createElement('article');
                entry.className = 'internal-note';
                const meta = document.createElement('div');
                meta.className = 'internal-note-meta';
                const author = document.createElement('strong');
                author.textContent = note.author || 'Department staff';
                const date = document.createElement('span');
                date.textContent = note.createdAt || '';
                const body = document.createElement('p');
                body.textContent = note.note;
                meta.append(author, date);
                entry.append(meta, body);
                internalNoteList.append(entry);
            });
        }
        internalNote.value = '';
        renderComplaintList();
    }

    async function loadComplaintDetail(complaintId) {
        const departmentId = activeDepartment.id;
        const requestId = ++complaintDetailRequestId;
        const result = await fetchNui('getComplaintDetail', {
            department: departmentId,
            complaintId,
        });
        if (requestId !== complaintDetailRequestId || activeDepartment?.id !== departmentId || activeTab !== 'review') return;
        if (!result?.ok) {
            showToast(result?.error || 'Could not load this complaint.', true);
            return;
        }
        renderComplaintDetail(result.complaint);
    }

    async function saveWorkflow() {
        if (!selectedComplaint) return;
        const departmentId = activeDepartment.id;
        const complaintId = selectedComplaint.id;
        const button = document.getElementById('save-workflow');
        button.disabled = true;
        const result = await fetchNui('updateWorkflow', {
            department: departmentId,
            complaintId,
            status: workflowStatus.value,
            assignee: workflowAssignee.value,
        });
        button.disabled = false;
        if (activeDepartment?.id !== departmentId || String(selectedComplaint?.id) !== String(complaintId)) return;
        if (!result?.ok) {
            showToast(result?.error || 'Could not update this complaint.', true);
            return;
        }
        showToast('Complaint updates saved.');
        await loadComplaints();
        await loadComplaintDetail(complaintId);
    }

    async function deleteResolvedComplaint() {
        if (!selectedComplaint || selectedComplaint.status !== 'resolved') return;

        const departmentId = activeDepartment.id;
        const complaintId = selectedComplaint.id;
        const reference = selectedComplaint.reference || complaintId;
        if (!await requestDeleteConfirmation(reference)) return;

        deleteComplaintButton.disabled = true;
        const result = await fetchNui('deleteComplaint', { department: departmentId, complaintId });
        deleteComplaintButton.disabled = false;
        if (activeDepartment?.id !== departmentId || String(selectedComplaint?.id) !== String(complaintId)) return;
        if (!result?.ok) {
            showToast(result?.error || 'Could not delete this complaint.', true);
            return;
        }

        complaints = complaints.filter((complaint) => String(complaint.id) !== String(complaintId));
        selectedComplaint = null;
        reviewRecord.classList.add('is-hidden');
        reviewEmpty.classList.remove('is-hidden');
        renderComplaintList();
        showToast('Resolved complaint and its notes deleted.');
    }

    async function addInternalNote(event) {
        event.preventDefault();
        if (!selectedComplaint) return;
        const departmentId = activeDepartment.id;
        const complaintId = selectedComplaint.id;
        const value = internalNote.value.trim();
        if (!value) {
            internalNote.reportValidity();
            return;
        }

        const result = await fetchNui('addInternalNote', {
            department: departmentId,
            complaintId,
            note: value,
        });
        if (activeDepartment?.id !== departmentId || String(selectedComplaint?.id) !== String(complaintId)) return;
        if (!result?.ok) {
            showToast(result?.error || 'Could not save this internal note.', true);
            return;
        }
        internalNote.value = '';
        await loadComplaintDetail(complaintId);
        showToast('Internal note added.');
    }

    async function submitComplaint(event) {
        event.preventDefault();
        if (!activeDepartment) return;

        if (currentSectionIndex < formSections.length - 1) {
            if (validateSection(currentSectionIndex)) setCurrentSection(currentSectionIndex + 1);
            return;
        }

        const invalidSection = findInvalidSection();
        if (invalidSection !== -1) {
            setCurrentSection(invalidSection);
            const invalid = [...formSections[invalidSection].element.querySelectorAll('input, textarea, select')]
                .find((control) => !control.checkValidity());
            invalid.reportValidity();
            invalid.focus();
            showToast('Please complete the required fields before submitting.', true);
            return;
        }

        const values = {};
        new FormData(complaintForm).forEach((value, key) => { values[key] = String(value); });
        const submitButton = document.getElementById('submit-complaint');
        submitButton.disabled = true;
        const departmentId = activeDepartment.id;
        const departmentLabel = activeDepartment.label;
        const result = await fetchNui('submit', { department: departmentId, values });
        submitButton.disabled = false;
        if (activeDepartment?.id !== departmentId || activeTab !== 'submit') return;

        if (!result?.ok) {
            showToast(result?.error || 'Could not submit the complaint.', true);
            return;
        }

        confirmationDepartment.textContent = departmentLabel;
        confirmationReference.textContent = String(result.reference || result.id);
        complaintForm.classList.add('is-hidden');
        confirmation.classList.remove('is-hidden');
    }

    function openInterface(data) {
        bootstrap = data.bootstrap;
        if (!bootstrap || !Array.isArray(bootstrap.departments) || bootstrap.departments.length === 0) {
            showToast('No authorised department is available.', true);
            return;
        }

        if (getAllowedTabletStyles().length === 0) {
            showToast('No supported tablet style is allowed in config.', true);
            return;
        }
        app.classList.remove('is-hidden');
        app.setAttribute('aria-hidden', 'false');

        const requestedDepartment = bootstrap.departments.find((entry) => entry.id === data.preferredDepartment);
        const requestedTab = new URLSearchParams(window.location.search).get('tab');
        activeTab = previewMode && ['submit', 'review'].includes(requestedTab) ? requestedTab : 'submit';
        selectDepartment((requestedDepartment || bootstrap.departments[0]).id);
    }

    function closeInterface() {
        app.classList.add('is-hidden');
        app.setAttribute('aria-hidden', 'true');
        fetchNui('close').catch(() => {});
    }

    document.getElementById('step-next').addEventListener('click', () => {
        if (validateSection(currentSectionIndex)) setCurrentSection(currentSectionIndex + 1);
    });
    document.getElementById('step-back').addEventListener('click', () => setCurrentSection(currentSectionIndex - 1));
    document.getElementById('another-complaint').addEventListener('click', () => {
        confirmation.classList.add('is-hidden');
        complaintForm.classList.remove('is-hidden');
        complaintForm.reset();
        setCurrentSection(0);
    });
    document.getElementById('refresh-complaints').addEventListener('click', loadComplaints);
    document.getElementById('save-workflow').addEventListener('click', saveWorkflow);
    deleteComplaintButton.addEventListener('click', deleteResolvedComplaint);
    cancelDeleteComplaintButton.addEventListener('click', () => closeDeleteConfirmation(false));
    confirmDeleteComplaintButton.addEventListener('click', () => closeDeleteConfirmation(true));
    deleteConfirmation.addEventListener('click', (event) => {
        if (event.target === deleteConfirmation) closeDeleteConfirmation(false);
    });
    deleteConfirmation.addEventListener('keydown', (event) => {
        if (event.key !== 'Tab') return;

        if (event.shiftKey && document.activeElement === cancelDeleteComplaintButton) {
            event.preventDefault();
            confirmDeleteComplaintButton.focus();
        } else if (!event.shiftKey && document.activeElement === confirmDeleteComplaintButton) {
            event.preventDefault();
            cancelDeleteComplaintButton.focus();
        }
    });
    document.getElementById('internal-note-form').addEventListener('submit', addInternalNote);
    complaintForm.addEventListener('submit', submitComplaint);
    closeButton.addEventListener('click', closeInterface);
    workspaceTabs.forEach((tab) => tab.addEventListener('click', () => selectTab(tab.dataset.tab)));
    window.addEventListener('keydown', (event) => {
        if (event.key !== 'Escape' || app.classList.contains('is-hidden')) return;
        if (!deleteConfirmation.classList.contains('is-hidden')) {
            closeDeleteConfirmation(false);
            return;
        }
        closeInterface();
    });
    window.addEventListener('message', (event) => {
        if (event.data?.action === 'open') openInterface(event.data);
    });

    if (previewMode) {
        const roles = {
            complainant: { canReview: false },
            staff: { canReview: true },
        };
        const role = roles[previewRole] || roles.complainant;
        const commonFields = [
            { name: 'incident_date', label: 'Date of incident', type: 'date', required: true, section: 'incident' },
            { name: 'location', label: 'Incident location', type: 'text', required: true, maxLength: 120, section: 'incident' },
            { name: 'complaint', label: 'What happened?', type: 'textarea', required: true, maxLength: 3000, section: 'details' },
            { name: 'outcome', label: 'What outcome are you seeking?', type: 'textarea', required: false, maxLength: 1500, section: 'outcome' },
        ];
        const previewFormFields = (contactName, contactLabel) => [
            commonFields[0],
            commonFields[1],
            { name: contactName, label: contactLabel, type: 'text', required: false, maxLength: 160, section: 'incident' },
            commonFields[2],
            commonFields[3],
        ];
        openInterface({
            preferredDepartment: new URLSearchParams(window.location.search).get('department') || 'police',
            bootstrap: {
                defaultStyle: 'rugged',
                tabletStyles: ['rugged'],
                departments: [
                    {
                        id: 'police',
                        label: 'Police Complaints',
                        image: 'web/images/police.png',
                        tabletStyle: 'rugged',
                        ...role,
                        form: { title: 'Police complaint', description: 'Submit a complaint relating to the police service.', fields: previewFormFields('officer_details', 'Officer or vehicle details') },
                    },
                    {
                        id: 'ambulance',
                        label: 'Ambulance Complaints',
                        image: 'web/images/ambulance.png',
                        tabletStyle: 'rugged',
                        ...role,
                        form: { title: 'Ambulance complaint', description: 'Submit a complaint relating to the ambulance service.', fields: previewFormFields('crew_details', 'Crew or vehicle details') },
                    },
                    {
                        id: 'fire',
                        label: 'Fire Service Complaints',
                        image: 'web/images/fire.png',
                        tabletStyle: 'rugged',
                        ...role,
                        form: { title: 'Fire service complaint', description: 'Submit a complaint relating to the fire and rescue service.', fields: previewFormFields('crew_details', 'Crew or appliance details') },
                    },
                ],
            },
        });
    }
})();
