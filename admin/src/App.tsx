import { FormEvent, useEffect, useMemo, useRef, useState } from 'react'
import { api, displayValue, getErrorMessage, getRows, isRecord, type ApiUser } from './api'

type Section = 'overview' | 'employees' | 'locations' | 'schedule' | 'corrections' | 'reports'

const navigation: { id: Section; label: string; icon: string; group: string }[] = [
  { id: 'overview', label: 'Ringkasan', icon: '◫', group: 'RUANG KERJA' },
  { id: 'employees', label: 'Karyawan', icon: '♙', group: 'SDM' },
  { id: 'locations', label: 'Lokasi', icon: '⌖', group: 'SDM' },
  { id: 'schedule', label: 'Jadwal kerja', icon: '▦', group: 'SDM' },
  { id: 'corrections', label: 'Koreksi absensi', icon: '↗', group: 'KEHADIRAN' },
  { id: 'reports', label: 'Laporan', icon: '▤', group: 'KEHADIRAN' },
]

const sectionTitles: Record<Section, string> = {
  overview: 'Ringkasan',
  employees: 'Karyawan',
  locations: 'Lokasi',
  schedule: 'Jadwal kerja',
  corrections: 'Permintaan koreksi',
  reports: 'Laporan kehadiran',
}

function firstValue(source: Record<string, unknown>, keys: string[]): unknown {
  for (const key of keys) if (source[key] !== undefined && source[key] !== null) return source[key]
  return undefined
}

function titleCase(value: string) {
  return value.replace(/([A-Z])/g, ' $1').replace(/^./, char => char.toUpperCase())
}

function dateInput(offsetMonths = 0) {
  const date = new Date()
  date.setMonth(date.getMonth() + offsetMonths)
  return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-01`
}

function App() {
  const [token, setToken] = useState<string | null>(null)
  const [user, setUser] = useState<ApiUser | null>(null)
  const [section, setSection] = useState<Section>('overview')
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [dashboard, setDashboard] = useState<unknown>(null)
  const [employees, setEmployees] = useState<Record<string, unknown>[]>([])
  const [locations, setLocations] = useState<Record<string, unknown>[]>([])
  const [corrections, setCorrections] = useState<Record<string, unknown>[]>([])
  const [schedule, setSchedule] = useState<unknown>(null)
  const [scheduleText, setScheduleText] = useState('')
  const [report, setReport] = useState<unknown>(null)
  const [from, setFrom] = useState(dateInput(-1))
  const [to, setTo] = useState(new Date().toISOString().slice(0, 10))
  const [showEmployeeForm, setShowEmployeeForm] = useState(false)
  const [showLocationForm, setShowLocationForm] = useState(false)
  const [refreshKey, setRefreshKey] = useState(0)

  useEffect(() => {
    if (!token) return
    let active = true
    setLoading(true)
    setError('')
    const load = async () => {
      try {
        switch (section) {
          case 'overview':
            setDashboard(await api.get('/admin/dashboard', token))
            break
          case 'employees':
            setEmployees(getRows(await api.get('/admin/employees', token)))
            break
          case 'locations':
            setLocations(getRows(await api.get('/admin/locations', token)))
            break
          case 'schedule': {
            const result = await api.get('/admin/schedule', token)
            setSchedule(result)
            setScheduleText(JSON.stringify(result, null, 2))
            break
          }
          case 'corrections':
            setCorrections(getRows(await api.get('/admin/corrections?status=pending', token)))
            break
          case 'reports': {
            const query = new URLSearchParams({ from, to })
            setReport(await api.get(`/admin/reports?${query}`, token))
            break
          }
        }
      } catch (requestError) {
        if (active) setError(getErrorMessage(requestError))
      } finally {
        if (active) setLoading(false)
      }
    }
    void load()
    return () => { active = false }
  }, [token, section, from, to, refreshKey])

  const onLogin = async (employeeCode: string, pin: string) => {
    setLoading(true)
    setError('')
    try {
      const result = await api.login(employeeCode, pin)
      setToken(result.accessToken)
      setUser(result.user || null)
      setSection('overview')
    } catch (loginError) {
      setError(getErrorMessage(loginError))
    } finally {
      setLoading(false)
    }
  }

  const logout = () => {
    setToken(null)
    setUser(null)
    setDashboard(null)
    setSection('overview')
    setNotice('')
    setError('')
  }

  const withFeedback = async (action: () => Promise<void>, successMessage: string) => {
    setLoading(true)
    setError('')
    setNotice('')
    try {
      await action()
      setNotice(successMessage)
      if (token) {
        if (section === 'employees') setEmployees(getRows(await api.get('/admin/employees', token)))
        if (section === 'locations') setLocations(getRows(await api.get('/admin/locations', token)))
        if (section === 'corrections') setCorrections(getRows(await api.get('/admin/corrections?status=pending', token)))
        if (section === 'schedule') {
          const current = await api.get('/admin/schedule', token)
          setSchedule(current)
          setScheduleText(JSON.stringify(current, null, 2))
        }
      }
    } catch (actionError) {
      setError(getErrorMessage(actionError))
    } finally {
      setLoading(false)
    }
  }

  const saveEmployee = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    if (!token) return
    const form = new FormData(event.currentTarget)
    const payload = {
      name: String(form.get('name') || ''),
      employeeCode: String(form.get('employeeCode') || ''),
      pin: String(form.get('pin') || ''),
      role: String(form.get('role') || ''),
      jobTitle: String(form.get('jobTitle') || ''),
      locationId: String(form.get('locationId') || ''),
    }
    void withFeedback(async () => {
      await api.post('/admin/employees', token, payload)
      setShowEmployeeForm(false)
    }, 'Data karyawan berhasil ditambahkan.')
  }

  const saveLocation = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    if (!token) return
    const form = new FormData(event.currentTarget)
    const payload = {
      name: String(form.get('name') || ''),
      address: String(form.get('address') || ''),
      latitude: Number(form.get('latitude')),
      longitude: Number(form.get('longitude')),
      radiusM: Number(form.get('radiusM')),
    }
    void withFeedback(async () => {
      await api.post('/admin/locations', token, payload)
      setShowLocationForm(false)
    }, 'Lokasi berhasil ditambahkan.')
  }

  const saveSchedule = () => {
    if (!token) return
    void withFeedback(async () => {
      let payload: unknown
      try {
        payload = JSON.parse(scheduleText)
      } catch {
        throw new Error('Format JSON jadwal tidak valid. Periksa kembali lalu coba lagi.')
      }
      if (!isRecord(payload) && !Array.isArray(payload)) {
        throw new Error('Jadwal harus berupa objek atau array JSON.')
      }
      await api.put('/admin/schedule', token, payload)
    }, 'Jadwal berhasil disimpan.')
  }

  const reviewCorrection = (row: Record<string, unknown>, status: 'approved' | 'rejected', reviewNote: string) => {
    if (!token) return
    const id = firstValue(row, ['id', '_id', 'correctionId'])
    if (id === undefined) {
      setError('Permintaan koreksi ini tidak memiliki ID sehingga tidak dapat diperbarui.')
      return
    }
    void withFeedback(async () => {
      await api.patch(`/admin/corrections/${encodeURIComponent(String(id))}`, token, { status, reviewNote })
    }, status === 'approved' ? 'Koreksi berhasil disetujui.' : 'Koreksi berhasil ditolak.')
  }

  const exportReport = async () => {
    if (!token) return
    setLoading(true)
    setError('')
    try {
      const response = await fetch(api.exportUrl(from, to), {
        headers: { Authorization: `Bearer ${token}`, Accept: 'text/csv' },
      })
      if (!response.ok) {
        let message = `Ekspor gagal (${response.status})`
        try {
          const body = await response.json() as { message?: string; error?: string }
          message = body.message || body.error || message
        } catch { /* Response may be plain text. */ }
        throw new Error(message)
      }
      const blob = await response.blob()
      const href = URL.createObjectURL(blob)
      const anchor = document.createElement('a')
      anchor.href = href
      anchor.download = `attendance-${from}-to-${to}.csv`
      document.body.appendChild(anchor)
      anchor.click()
      anchor.remove()
      URL.revokeObjectURL(href)
      setNotice('Laporan CSV berhasil diunduh.')
    } catch (exportError) {
      setError(getErrorMessage(exportError))
    } finally {
      setLoading(false)
    }
  }

  if (!token) {
    return <Login onLogin={onLogin} loading={loading} error={error} />
  }

  return (
    <div className="app-shell">
      <aside className="sidebar">
        <div className="brand">
          <div className="brand-mark">p.</div>
              <div><strong>peopleflow</strong><span>SDM & kehadiran</span></div>
        </div>
        <div className="workspace-label">RUANG KERJA ADMIN</div>
        {navigation.map((item, index) => (
          <div key={item.group}>
            {(index === 0 || navigation[index - 1].group !== item.group) && <div className="nav-group">{item.group}</div>}
            <button className={`nav-item ${section === item.id ? 'active' : ''}`} onClick={() => { setSection(item.id); setError(''); setNotice('') }}>
              <span className="nav-icon">{item.icon}</span><span>{item.label}</span>
              {item.id === 'corrections' && corrections.length > 0 && <span className="nav-count">{corrections.length}</span>}
            </button>
          </div>
        ))}
        <div className="sidebar-bottom">
          <div className="help-card"><span className="help-dot">?</span><div><strong>Butuh bantuan?</strong><small>Lihat panduan admin</small></div><span className="help-arrow">↗</span></div>
          <div className="user-chip">
            <div className="avatar">{(user?.name || user?.employeeCode || 'A').toString().slice(0, 1).toUpperCase()}</div>
            <div className="user-meta"><strong>{displayValue(user?.name || user?.employeeCode || 'Administrator')}</strong><small>{displayValue(user?.role || 'Administrator')}</small></div>
            <button className="logout-button" onClick={logout} title="Keluar" aria-label="Keluar">↪</button>
          </div>
        </div>
      </aside>

      <main className="main-content">
        <header className="topbar">
          <div className="breadcrumbs"><span>Ruang kerja</span><span className="crumb-slash">/</span><strong>{sectionTitles[section]}</strong></div>
          <div className="topbar-right">
            <span className="connection-pill"><i /> API aktif</span>
            <button className="top-icon" onClick={() => { setError(''); setRefreshKey(value => value + 1) }} title="Muat ulang bagian ini" aria-label="Muat ulang">↻</button>
            <div className="avatar small">{(user?.name || 'A').toString().slice(0, 1).toUpperCase()}</div>
          </div>
        </header>
        <div className="page-wrap">
          <div className="page-heading">
            <div>
              <div className="eyebrow">{section === 'overview' ? 'RINGKASAN RUANG KERJA' : 'SDM & KEHADIRAN'}</div>
              <h1>{sectionTitles[section]}<span className="heading-period">.</span></h1>
              <p>{pageDescription(section)}</p>
            </div>
            <div className="heading-actions">
              {section === 'employees' && <button className="button primary" onClick={() => setShowEmployeeForm(true)}><span>＋</span> Tambah karyawan</button>}
              {section === 'locations' && <button className="button primary" onClick={() => setShowLocationForm(true)}><span>＋</span> Tambah lokasi</button>}
            </div>
          </div>

          {error && <div role="alert" className="alert error"><span>!</span><div><strong>Terjadi kendala</strong><p>{error}</p></div><button onClick={() => setError('')} aria-label="Tutup pesan kesalahan">×</button></div>}
          {notice && <div role="status" className="alert success"><span>✓</span><div><strong>Berhasil</strong><p>{notice}</p></div><button onClick={() => setNotice('')} aria-label="Tutup pesan">×</button></div>}
          {loading && <div className="loading-line"><span /> Memuat data…</div>}

          {section === 'overview' && <Overview data={dashboard} onNavigate={setSection} />}
          {section === 'employees' && <Employees rows={employees} onAdd={() => setShowEmployeeForm(true)} />}
          {section === 'locations' && <Locations rows={locations} onAdd={() => setShowLocationForm(true)} />}
          {section === 'schedule' && <Schedule data={schedule} text={scheduleText} onChange={setScheduleText} onSave={saveSchedule} />}
          {section === 'corrections' && <Corrections rows={corrections} onReview={reviewCorrection} />}
          {section === 'reports' && <Reports data={report} from={from} to={to} setFrom={setFrom} setTo={setTo} onExport={exportReport} />}
        </div>
      </main>
      {showEmployeeForm && <EmployeeModal onClose={() => setShowEmployeeForm(false)} onSubmit={saveEmployee} />}
      {showLocationForm && <LocationModal onClose={() => setShowLocationForm(false)} onSubmit={saveLocation} />}
    </div>
  )
}

function pageDescription(section: Section) {
  const descriptions: Record<Section, string> = {
    overview: 'Pantau tim dan kehadiran hari ini secara ringkas.',
    employees: 'Kelola data, jabatan, dan peran karyawan.',
    locations: 'Kelola lokasi kerja untuk absensi dan geofence.',
    schedule: 'Tinjau dan perbarui jam kerja tim.',
    corrections: 'Tinjau permintaan koreksi catatan kehadiran.',
    reports: 'Lihat data kehadiran dan unduh laporan CSV.',
  }
  return descriptions[section]
}

function Login({ onLogin, loading, error }: { onLogin: (employeeCode: string, pin: string) => Promise<void>; loading: boolean; error: string }) {
  const [employeeCode, setEmployeeCode] = useState('')
  const [pin, setPin] = useState('')
  const [showPin, setShowPin] = useState(false)
  return (
    <div className="login-shell">
      <div className="login-art">
        <div className="login-brand"><span className="brand-mark">p.</span><strong>peopleflow</strong></div>
        <div className="art-copy"><div className="art-tag"><i /> TIM YANG KOMPAK</div><h1>Kerja lebih<br /><em>mengalir.</em></h1><p>Kelola karyawan, kehadiran, dan operasional harian tim Anda dalam satu tempat.</p></div>
        <div className="art-card"><div className="art-card-top"><div><small>AKTIVITAS TIM</small><strong>Ringkasan hari ini</strong></div><span>↗</span></div><div className="pulse-bar"><i /><i /><i /><i /><i /><i /><i /><i /><i /><i /><i /><i /></div><div className="art-card-bottom"><span>Berjalan baik</span><strong>Info terkini untuk tim Anda</strong></div></div>
        <div className="login-art-footer">UTAMAKAN KARYAWAN</div>
      </div>
      <div className="login-panel">
        <div className="login-mobile-brand"><span className="brand-mark">p.</span><strong>peopleflow</strong></div>
        <div className="login-form-wrap">
          <div className="login-kicker">SELAMAT DATANG KEMBALI</div>
          <h2>Masuk ke<br />ruang kerja</h2>
          <p className="login-intro">Gunakan kode karyawan dan PIN yang diberikan administrator.</p>
          {error && <div className="login-error" role="alert"><span>!</span>{error}</div>}
          <form onSubmit={event => { event.preventDefault(); void onLogin(employeeCode.trim(), pin) }}>
            <label htmlFor="employeeCode">Kode karyawan</label>
            <div className="input-wrap"><span className="input-icon">♙</span><input id="employeeCode" autoComplete="username" value={employeeCode} onChange={event => setEmployeeCode(event.target.value)} placeholder="Masukkan kode karyawan" required /></div>
            <div className="label-row"><label htmlFor="pin">PIN</label></div>
            <div className="input-wrap"><span className="input-icon">⌑</span><input id="pin" type={showPin ? 'text' : 'password'} inputMode="numeric" autoComplete="current-password" value={pin} onChange={event => setPin(event.target.value)} placeholder="Masukkan PIN" required /><button className="show-pin" type="button" onClick={() => setShowPin(value => !value)}>{showPin ? 'Sembunyikan' : 'Tampilkan'}</button></div>
            <button className="button login-button" type="submit" disabled={loading}>{loading ? 'Sedang masuk…' : 'Masuk'}<span>→</span></button>
          </form>
          <div className="login-note"><span>♧</span> Sesi Anda dikelola dengan aman dan bersifat pribadi.</div>
        </div>
        <div className="login-footer"><span>© {new Date().getFullYear()} Peopleflow</span><span>Portal admin</span></div>
      </div>
    </div>
  )
}

function Overview({ data, onNavigate }: { data: unknown; onNavigate: (section: Section) => void }) {
  const record = isRecord(data) ? (isRecord(data.data) ? data.data : data) : {}
  const statsSource = isRecord(record.stats) ? record.stats : record
  const metrics = [
    { label: 'Total karyawan', keys: ['totalEmployees', 'employeeCount', 'employees'], icon: '♙', color: 'violet' },
    { label: 'Hadir hari ini', keys: ['presentToday', 'present', 'todayPresent'], icon: '✓', color: 'green' },
    { label: 'Terlambat', keys: ['lateToday', 'lateArrivals', 'late'], icon: '◷', color: 'amber' },
    { label: 'Koreksi menunggu', keys: ['pendingCorrections', 'pending', 'correctionsPending'], icon: '↗', color: 'blue' },
  ]
  const hasData = data !== null
  const dateText = new Intl.DateTimeFormat('id-ID', { weekday: 'long', month: 'long', day: 'numeric' }).format(new Date())
  const attendance = firstValue(statsSource, ['attendanceRate', 'attendancePercentage', 'attendanceRatePercent'])
  const rate = typeof attendance === 'number' ? (attendance <= 1 ? attendance * 100 : attendance) : undefined
  return (
    <>
      <section className="welcome-banner">
          <div className="welcome-copy"><div className="banner-label"><i /> {dateText.toUpperCase()}</div><h2>Kerja hebat dimulai<br />dari <em>tim yang solid.</em></h2><p>Data karyawan, kehadiran, dan operasional harian dalam satu tempat.</p><button className="banner-link" onClick={() => onNavigate('employees')}>Lihat data karyawan <span>→</span></button></div>
        <div className="banner-graphic" aria-hidden="true"><div className="orbit orbit-one" /><div className="orbit orbit-two" /><div className="orbit orbit-three" /><div className="orbit-center">p.</div><div className="orbit-avatar avatar-one">A</div><div className="orbit-avatar avatar-two">M</div><div className="orbit-avatar avatar-three">J</div><div className="orbit-avatar avatar-four">S</div></div>
      </section>
      <div className="section-title-row"><div><h2>Ringkasan hari ini</h2><p>Data terkini dari ruang kerja Anda</p></div><span className="updated-label"><i /> Terhubung ke API</span></div>
      <div className="metric-grid">
        {metrics.map(metric => {
          const value = hasData ? firstValue(statsSource, metric.keys) : undefined
          const shown = typeof value === 'object' && value !== null ? '—' : displayValue(value)
          return <div className="metric-card" key={metric.label}><div className={`metric-icon ${metric.color}`}>{metric.icon}</div><div className="metric-label">{metric.label}</div><div className="metric-value">{shown}</div><div className="metric-foot">{value === undefined ? 'Tidak tersedia di respons API' : 'Total saat ini'}</div></div>
        })}
      </div>
      <div className="overview-lower">
        <section className="panel attendance-panel"><div className="panel-heading"><div><h3>Ringkasan kehadiran</h3><p>Ikhtisar kehadiran hari ini</p></div><span className="panel-icon">◷</span></div>
          <div className="attendance-display"><div className="donut" style={{ '--progress': `${rate ?? 0}%` } as React.CSSProperties}><div><strong>{rate === undefined ? '—' : `${Math.round(rate)}%`}</strong><small>kehadiran</small></div></div><div className="attendance-legend"><span><i className="legend-green" /> Hadir</span><span><i className="legend-gray" /> Belum hadir</span><small>{rate === undefined ? 'Persentase kehadiran tidak tersedia dari API' : 'Berdasarkan data dasbor terbaru'}</small></div></div>
        </section>
        <section className="panel quick-panel"><div className="panel-heading"><div><h3>Aksi cepat</h3><p>Kelola kebutuhan umum dengan mudah</p></div></div>
          {[{ label: 'Tambah karyawan', sub: 'Buat profil anggota tim', page: 'employees' as Section, icon: '＋' }, { label: 'Tinjau koreksi', sub: 'Periksa permintaan koreksi absensi', page: 'corrections' as Section, icon: '↗' }, { label: 'Lihat laporan kehadiran', sub: 'Tinjau tren kehadiran tim', page: 'reports' as Section, icon: '▤' }].map(action => <button key={action.page} className="quick-action" onClick={() => onNavigate(action.page)}><span className="quick-icon">{action.icon}</span><span className="quick-copy"><strong>{action.label}</strong><small>{action.sub}</small></span><span className="quick-arrow">→</span></button>)}
        </section>
      </div>
      {!data && <EmptyHint text="Data ringkasan akan muncul setelah API tersedia." />}
    </>
  )
}

function Employees({ rows, onAdd }: { rows: Record<string, unknown>[]; onAdd: () => void }) {
  const columns = [
    { label: 'KARYAWAN', keys: ['name', 'fullName', 'employeeName', 'employeeCode'] },
    { label: 'KODE KARYAWAN', keys: ['employeeCode', 'code'] },
    { label: 'PERAN', keys: ['role'] },
    { label: 'JABATAN', keys: ['jobTitle', 'position'] },
    { label: 'ID LOKASI', keys: ['locationId'] },
    { label: 'STATUS', keys: ['status', 'employmentStatus'] },
  ]
  return <section className="panel table-panel"><div className="table-toolbar"><div><h3>Direktori karyawan</h3><p>{rows.length} karyawan diterima dari API</p></div><button className="button secondary" onClick={onAdd}>＋ Tambah karyawan</button></div>
    {rows.length ? <DataTable rows={rows} columns={columns} /> : <EmptyState title="Belum ada data karyawan" text="Tambahkan karyawan atau periksa kembali setelah data tersedia di API." />}
  </section>
}

function Locations({ rows, onAdd }: { rows: Record<string, unknown>[]; onAdd: () => void }) {
  const columns = [
    { label: 'LOKASI', keys: ['name', 'locationName'] },
    { label: 'ALAMAT', keys: ['address', 'fullAddress'] },
    { label: 'KOORDINAT', keys: ['latitude', 'longitude'] },
    { label: 'RADIUS GEOFENCE', keys: ['radiusM', 'radiusMeters', 'geofenceRadius'] },
    { label: 'STATUS', keys: ['status', 'active'] },
  ]
  return <section className="panel table-panel"><div className="table-toolbar"><div><h3>Lokasi kerja</h3><p>{rows.length} lokasi diterima dari API</p></div><button className="button secondary" onClick={onAdd}>＋ Tambah lokasi</button></div>
    {rows.length ? <DataTable rows={rows} columns={columns} /> : <EmptyState title="Belum ada data lokasi" text="Tambahkan lokasi kerja untuk mengatur titik absensi." />}
  </section>
}

function DataTable({ rows, columns }: { rows: Record<string, unknown>[]; columns: { label: string; keys: string[] }[] }) {
  return <div className="table-scroll"><table><thead><tr>{columns.map(column => <th key={column.label}>{column.label}</th>)}</tr></thead><tbody>{rows.map((row, index) => <tr key={String(firstValue(row, ['id', '_id', 'employeeCode', 'code']) ?? index)}>{columns.map((column, columnIndex) => {
    const value = firstValue(row, column.keys)
    const text = column.label === 'RADIUS GEOFENCE' && value !== undefined ? `${displayValue(value)} m` : column.label === 'STATUS' && typeof value === 'boolean' ? (value ? 'Aktif' : 'Nonaktif') : column.label === 'KOORDINAT' && isRecord(row) ? `${displayValue(row.latitude)}, ${displayValue(row.longitude)}` : displayValue(value)
    const isStatus = column.label === 'STATUS' && text !== '—'
    const name = columnIndex === 0
    return <td key={column.label}>{name && <span className="row-avatar">{String(value || '?').trim().slice(0, 1).toUpperCase()}</span>}<span className={`${name ? 'primary-cell' : ''} ${isStatus ? 'status-cell' : ''}`}>{isStatus && <i className={/aktif|approved|present|hadir/i.test(text) ? 'status-good' : 'status-neutral'} />}{text}</span></td>
  })}</tr>)}</tbody></table></div>
}

function Schedule({ data, text, onChange, onSave }: { data: unknown; text: string; onChange: (value: string) => void; onSave: () => void }) {
  return <div className="schedule-layout"><section className="panel schedule-panel"><div className="panel-heading"><div><h3>Pengaturan jadwal</h3><p>Perbarui jadwal sesuai struktur yang didukung API.</p></div><span className="panel-icon">▦</span></div>
    <div className="schedule-note"><span>i</span><p>Edit jadwal dalam format JSON. Respons API saat ini ditampilkan sebagai acuan; kolom yang tidak diubah akan tetap dipertahankan.</p></div>
    <label className="json-label" htmlFor="scheduleJson">JSON JADWAL</label><textarea id="scheduleJson" className="json-editor" spellCheck={false} value={text} onChange={event => onChange(event.target.value)} placeholder={'{\n  \"startTime\": \"09:00\",\n  \"endTime\": \"17:00\"\n}'} />
    <div className="schedule-footer"><span>{data === null ? 'Jadwal belum dimuat' : 'Perubahan dikirim langsung ke API'}</span><button className="button primary" onClick={onSave}>Simpan jadwal <span>→</span></button></div>
  </section><aside className="schedule-side panel"><div className="side-icon">◷</div><h3>Selaraskan jadwal tim</h3><p>Pastikan jam kerja sesuai ketentuan yang digunakan sistem absensi.</p><div className="side-divider" /><div className="side-tip"><strong>Sebelum menyimpan</strong><span>Pastikan JSON sesuai format jadwal API. JSON yang tidak valid tidak akan dikirim.</span></div></aside></div>
}

function Corrections({ rows, onReview }: { rows: Record<string, unknown>[]; onReview: (row: Record<string, unknown>, status: 'approved' | 'rejected', note: string) => void }) {
  const [notes, setNotes] = useState<Record<string, string>>({})
  return <section className="correction-list"><div className="table-toolbar correction-toolbar"><div><h3>Permintaan menunggu</h3><p>{rows.length} menunggu peninjauan Anda</p></div><span className="pending-pill">{rows.length} MENUNGGU</span></div>
    {rows.length ? rows.map((row, index) => {
      const id = String(firstValue(row, ['id', '_id', 'correctionId']) ?? index)
      const person = firstValue(row, ['employeeName', 'name', 'employeeCode']) || 'Karyawan'
      const kind = firstValue(row, ['type', 'correctionType', 'requestType']) || 'Koreksi absensi'
      const date = firstValue(row, ['date', 'attendanceDate', 'requestedDate'])
      const requested = firstValue(row, ['requestedTime', 'correctedTime', 'time'])
      const reason = firstValue(row, ['reason', 'note', 'description']) || 'Tidak ada alasan yang diberikan.'
      return <article className="correction-card panel" key={id}><div className="correction-top"><div className="correction-person"><div className="row-avatar large">{String(person).slice(0, 1).toUpperCase()}</div><div><strong>{displayValue(person)}</strong><small>{displayValue(firstValue(row, ['employeeCode', 'code']))}</small></div></div><span className="correction-kind">{displayValue(kind)}</span></div>
        <div className="correction-details"><div><small>TANGGAL ABSENSI</small><strong>{displayValue(date)}</strong></div><div><small>WAKTU YANG DIMINTA</small><strong>{displayValue(requested)}</strong></div><div className="reason-detail"><small>ALASAN</small><strong>{displayValue(reason)}</strong></div></div>
        <div className="review-row"><input value={notes[id] || ''} onChange={event => setNotes(current => ({ ...current, [id]: event.target.value }))} placeholder="Tambahkan catatan peninjauan (opsional)" aria-label={`Catatan peninjauan untuk ${person}`} /><button className="button reject" onClick={() => onReview(row, 'rejected', notes[id] || '')}>Tolak</button><button className="button approve" onClick={() => onReview(row, 'approved', notes[id] || '')}>Setujui <span>✓</span></button></div>
      </article>
    }) : <section className="panel"><EmptyState title="Semua sudah ditinjau" text="Tidak ada permintaan koreksi yang menunggu dari API." /></section>}
  </section>
}

function Reports({ data, from, to, setFrom, setTo, onExport }: { data: unknown; from: string; to: string; setFrom: (value: string) => void; setTo: (value: string) => void; onExport: () => void }) {
  const rows = getRows(data)
  const record = isRecord(data) ? (isRecord(data.data) ? data.data : data) : {}
  const summary = isRecord(record.summary) ? record.summary : {}
  const reportLabels: Record<string, string> = {
    totalRecords: 'Jumlah catatan',
    totalEmployees: 'Total karyawan',
    present: 'Hadir',
    absent: 'Tidak hadir',
    late: 'Terlambat',
    attendanceRate: 'Persentase kehadiran',
    employeeCode: 'Kode karyawan',
    employeeName: 'Nama karyawan',
    attendanceDate: 'Tanggal absensi',
    checkIn: 'Waktu masuk',
    checkOut: 'Waktu pulang',
    status: 'Status',
    location: 'Lokasi',
  }
  const columns = rows.length ? Object.keys(rows[0]).slice(0, 7).map(key => ({ label: reportLabels[key] || titleCase(key), keys: [key] })) : []
  const summaryItems = useMemo(() => {
    const candidates = Object.entries(summary).slice(0, 4)
    if (candidates.length) return candidates
    const keys = ['totalRecords', 'totalEmployees', 'present', 'absent', 'late', 'attendanceRate']
    return keys.filter(key => record[key] !== undefined).map(key => [key, record[key]] as [string, unknown])
  }, [record, summary])
  return <div className="report-page"><section className="panel report-filter"><div className="report-filter-copy"><div className="report-icon">▤</div><div><h3>Buat laporan</h3><p>Pilih rentang tanggal untuk melihat catatan kehadiran.</p></div></div><div className="date-controls"><label>DARI<input type="date" value={from} max={to} onChange={event => setFrom(event.target.value)} /></label><span className="date-arrow">→</span><label>SAMPAI<input type="date" value={to} min={from} onChange={event => setTo(event.target.value)} /></label><button className="button export-button" onClick={onExport}>↓ <span>Unduh CSV</span></button></div></section>
    {summaryItems.length > 0 && <div className="report-summary">{summaryItems.map(([key, value]) => <div className="panel report-stat" key={key}><small>{(reportLabels[key] || titleCase(key)).toUpperCase()}</small><strong>{displayValue(value)}</strong></div>)}</div>}
    <section className="panel table-panel report-results"><div className="table-toolbar"><div><h3>Catatan kehadiran</h3><p>{rows.length} catatan pada {from} hingga {to}</p></div><span className="report-range">{from} — {to}</span></div>
      {rows.length ? <DataTable rows={rows} columns={columns} /> : <EmptyState title={data ? 'Tidak ada catatan pada rentang ini' : 'Data laporan belum tersedia'} text={data ? 'Coba rentang tanggal lain untuk melihat catatan kehadiran.' : 'Pilih rentang tanggal. Hasil akan tampil setelah API merespons.'} />}
    </section>
  </div>
}

function EmptyState({ title, text }: { title: string; text: string }) {
  return <div className="empty-state"><div className="empty-art"><span>⌕</span></div><h3>{title}</h3><p>{text}</p></div>
}

function EmptyHint({ text }: { text: string }) {
  return <div className="empty-hint"><span>i</span>{text}</div>
}

function EmployeeModal({ onClose, onSubmit }: { onClose: () => void; onSubmit: (event: FormEvent<HTMLFormElement>) => void }) {
  return <Modal title="Tambah karyawan" subtitle="Buat data karyawan baru." onClose={onClose} onSubmit={onSubmit}>
    <div className="form-grid">
      <Field label="Nama" name="name" placeholder="Nama lengkap" required />
      <Field label="Kode karyawan" name="employeeCode" placeholder="Contoh: EMP-104" required />
      <Field label="PIN awal" name="pin" type="password" inputMode="numeric" placeholder="Buat PIN awal" required />
      <Field label="Peran" name="role" placeholder="Contoh: employee" required />
      <Field label="Jabatan" name="jobTitle" placeholder="Contoh: Staf operasional" required />
      <Field label="ID lokasi" name="locationId" placeholder="Masukkan ID lokasi" required />
    </div>
  </Modal>
}

function LocationModal({ onClose, onSubmit }: { onClose: () => void; onSubmit: (event: FormEvent<HTMLFormElement>) => void }) {
  const latitudeRef = useRef<HTMLInputElement>(null)
  const longitudeRef = useRef<HTMLInputElement>(null)
  const [isLocating, setIsLocating] = useState(false)
  const [locationMessage, setLocationMessage] = useState('')
  const [hasLocationError, setHasLocationError] = useState(false)

  const useCurrentLocation = () => {
    if (!navigator.geolocation) {
      setHasLocationError(true)
      setLocationMessage('Browser ini tidak mendukung akses lokasi.')
      return
    }

    setIsLocating(true)
    setHasLocationError(false)
    setLocationMessage('Meminta koordinat GPS perangkat admin…')
    navigator.geolocation.getCurrentPosition(
      ({ coords }) => {
        if (!latitudeRef.current || !longitudeRef.current) {
          setIsLocating(false)
          setLocationMessage('Kolom koordinat tidak tersedia.')
          return
        }
        latitudeRef.current.value = coords.latitude.toFixed(6)
        longitudeRef.current.value = coords.longitude.toFixed(6)
        setIsLocating(false)
        setHasLocationError(false)
        setLocationMessage(`Koordinat terisi. Akurasi lokasi perangkat ±${Math.round(coords.accuracy)} m; periksa sebelum disimpan.`)
      },
      error => {
        setIsLocating(false)
        setHasLocationError(true)
        setLocationMessage(
          error.code === error.PERMISSION_DENIED
            ? 'Izin lokasi ditolak. Izinkan akses lokasi untuk halaman dashboard ini.'
            : error.code === error.TIMEOUT
              ? 'Waktu pencarian lokasi habis. Coba lagi atau isi koordinat secara manual.'
              : 'Lokasi tidak tersedia. Coba lagi atau isi koordinat secara manual.',
        )
      },
      { enableHighAccuracy: true, timeout: 15000, maximumAge: 0 },
    )
  }

  return <Modal title="Tambah lokasi" subtitle="Atur lokasi kerja untuk absensi." onClose={onClose} onSubmit={onSubmit}>
    <div className="form-grid">
      <Field label="Nama" name="name" placeholder="Contoh: Kantor pusat" required />
      <Field label="Alamat" name="address" placeholder="Alamat lengkap" required />
      <div className="location-picker">
        <button type="button" className="button secondary" onClick={useCurrentLocation} disabled={isLocating}>
          {isLocating ? 'Mencari lokasi…' : '◎ Gunakan GPS perangkat admin'}
        </button>
        <p role="status" aria-live="polite" className={`location-message${hasLocationError ? ' error' : isLocating || !locationMessage ? ' muted' : ''}`}>
          {locationMessage || 'Pilih GPS perangkat admin atau isi koordinat kantor secara manual.'}
        </p>
      </div>
      <Field label="Latitude" name="latitude" inputRef={latitudeRef} type="number" min="-90" max="90" step="any" placeholder="Contoh: -6.200000" required />
      <Field label="Longitude" name="longitude" inputRef={longitudeRef} type="number" min="-180" max="180" step="any" placeholder="Contoh: 106.816666" required />
      <Field label="Radius geofence (meter)" name="radiusM" type="number" min="1" step="1" placeholder="Contoh: 150" required />
    </div>
  </Modal>
}

function Field({ label, name, placeholder, type = 'text', required = false, min, max, step, inputMode, inputRef }: { label: string; name: string; placeholder: string; type?: string; required?: boolean; min?: string; max?: string; step?: string; inputMode?: 'numeric'; inputRef?: React.Ref<HTMLInputElement> }) {
  return <label className="form-field">{label}<input ref={inputRef} name={name} type={type} inputMode={inputMode} placeholder={placeholder} required={required} min={min} max={max} step={step} /></label>
}

function Modal({ title, subtitle, onClose, onSubmit, children }: { title: string; subtitle: string; onClose: () => void; onSubmit: (event: FormEvent<HTMLFormElement>) => void; children: React.ReactNode }) {
  return <div className="modal-backdrop" onMouseDown={event => { if (event.target === event.currentTarget) onClose() }}><section className="modal panel" role="dialog" aria-modal="true" aria-labelledby="modal-title"><div className="modal-heading"><div><h2 id="modal-title">{title}</h2><p>{subtitle}</p></div><button className="modal-close" onClick={onClose} aria-label="Tutup dialog">×</button></div><form onSubmit={onSubmit}>{children}<div className="modal-actions"><button type="button" className="button secondary" onClick={onClose}>Batal</button><button type="submit" className="button primary">Simpan perubahan <span>→</span></button></div></form></section></div>
}

export default App
